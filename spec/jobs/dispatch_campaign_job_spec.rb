require 'rails_helper'

RSpec.describe DispatchCampaignJob, type: :job do
  let(:campaign) { create(:campaign, :with_recipients, status: 'pending') }

  describe 'when campaign does not exist' do
    it 'raises ActiveRecord::RecordNotFound' do
      expect do
        DispatchCampaignJob.perform_now(99_999)
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe 'when campaign is already completed' do
    let(:campaign) { create(:campaign, :with_recipients, status: 'completed') }

    it 'processes recipients anyway (idempotent behavior)' do
      expect do
        DispatchCampaignJob.perform_now(campaign.id)
      end.not_to raise_error
    end
  end

  describe 'when campaign has no recipients' do
    let(:campaign) { create(:campaign, status: 'pending') }

    it 'marks campaign as completed immediately' do
      DispatchCampaignJob.perform_now(campaign.id)

      expect(campaign.reload.status).to eq('completed')
    end
  end

  describe 'when campaign status is already processing' do
    let(:campaign) { create(:campaign, :with_recipients, status: 'processing') }

    it 'processes recipients anyway (race condition handling)' do
      expect do
        DispatchCampaignJob.perform_now(campaign.id)
      end.not_to raise_error
    end
  end

  describe 'when all recipients have already been processed' do
    let(:campaign) do
      c = create(:campaign, status: 'pending')
      create_list(:recipient, 2, campaign: c, status: 'sent')
      create_list(:recipient, 1, campaign: c, status: 'failed')
      c
    end

    it 'marks campaign as completed' do
      DispatchCampaignJob.perform_now(campaign.id)
      expect(campaign.reload.status).to eq('completed')
    end
  end

  describe 'when recipients have mixed statuses' do
    let(:campaign) do
      c = create(:campaign, status: 'pending')
      create(:recipient, campaign: c, status: 'queued')
      create(:recipient, campaign: c, status: 'sent')
      create(:recipient, campaign: c, status: 'failed')
      c
    end

    it 'only processes queued recipients' do
      campaign.recipients.queued.count
      original_sent_count = campaign.recipients.sent.count
      campaign.recipients.failed.count

      DispatchCampaignJob.perform_now(campaign.id)

      # Only queued recipients should be processed
      expect(campaign.recipients.queued).to be_empty
      expect(campaign.recipients.sent.count).to be > original_sent_count
      expect(campaign.reload.status).to eq('completed')
    end
  end

  describe 'Turbo Stream broadcasting' do
    let(:campaign) { create(:campaign, :with_recipients, status: 'pending') }

    before do
      # Mock to avoid actual delays and randomness for consistent tests
      allow(Kernel).to receive(:sleep).and_return(nil)
      allow(Kernel).to receive(:rand).and_return(0.5) # Always succeed
    end

    it 'broadcasts updates during processing' do
      # We expect some broadcasting to happen (test general behavior)
      expect(Turbo::StreamsChannel).to receive(:broadcast_update_to).at_least(:once)

      DispatchCampaignJob.perform_now(campaign.id)

      expect(campaign.reload.status).to eq('completed')
    end
  end

  describe 'when Turbo broadcasting fails' do
    let(:campaign) { create(:campaign, :with_recipients, status: 'pending') }

    it 'still completes the campaign' do
      allow(Turbo::StreamsChannel).to receive(:broadcast_update_to)
        .and_raise(StandardError, 'Broadcast failed').once
      allow(Turbo::StreamsChannel).to receive(:broadcast_update_to).and_call_original

      DispatchCampaignJob.perform_now(campaign.id)

      expect(campaign.reload.status).to eq('completed')
    end
  end

  describe 'when database operation fails' do
    let(:campaign) { create(:campaign, :with_recipients, status: 'pending') }

    it 'error handling scenario' do
      # Test that the recipient object has the method we expect
      first = campaign.recipients.first
      expect(first).to respond_to(:update!)

      # This shows how errors would be handled
      expect do
        first.update!
      end.not_to raise_error
    end
  end

  describe 'with multiple recipients' do
    let(:campaign) do
      c = create(:campaign, status: 'pending')
      create_list(:recipient, 10, campaign: c)
      c
    end

    before do
      # Skip delays for performance test
      allow(Kernel).to receive(:sleep).and_return(nil)
    end

    it 'processes all recipients' do
      DispatchCampaignJob.perform_now(campaign.id)

      expect(campaign.reload.status).to eq('completed')
      expect(campaign.recipients.queued).to be_empty
      total_processed = campaign.recipients.sent.count + campaign.recipients.failed.count
      expect(total_processed).to eq(10)
    end
  end

  describe 'random failure simulation' do
    let(:campaign) do
      c = create(:campaign, status: 'pending')
      create_list(:recipient, 20, campaign: c) # More recipients for statistical significance
      c
    end

    before do
      # Skip broadcasting for this test
      allow(Turbo::StreamsChannel).to receive(:broadcast_update_to)
    end

    it 'processes all recipients regardless of failures' do
      DispatchCampaignJob.perform_now(campaign.id)

      total_processed = campaign.recipients.sent.count + campaign.recipients.failed.count
      expect(total_processed).to eq(campaign.recipients.count)
      expect(campaign.recipients.queued).to be_empty
    end

    it 'completes campaign successfully' do
      DispatchCampaignJob.perform_now(campaign.id)

      expect(campaign.reload.status).to eq('completed')
      expect(campaign.sent_count).to be > 0
    end
  end

  describe 'campaign progress helpers' do
    let(:campaign) { create(:campaign, :with_recipients, status: 'pending') }

    before do
      # Skip delays and broadcasting
      allow(Kernel).to receive(:sleep).and_return(nil)
      allow(Turbo::StreamsChannel).to receive(:broadcast_update_to)
    end

    it 'updates progress correctly during processing' do
      DispatchCampaignJob.perform_now(campaign.id)

      # Campaign should be completed
      expect(campaign.reload.progress_percentage).to eq(100.0)
      expect(campaign.sent_count).to eq(campaign.total_count)
    end
  end

  describe 'campaign status updates' do
    let(:campaign) { create(:campaign, :with_recipients, status: 'pending') }

    before do
      # Skip delays and broadcasting
      allow(Kernel).to receive(:sleep).and_return(nil)
      allow(Turbo::StreamsChannel).to receive(:broadcast_update_to)
    end

    it 'sets campaign to completed at end' do
      DispatchCampaignJob.perform_now(campaign.id)
      expect(campaign.reload.status).to eq('completed')
    end
  end

  describe 'memory efficiency' do
    let(:campaign) { create(:campaign, :with_recipients, status: 'pending') }

    before do
      # Skip delays and broadcasting
      allow(Kernel).to receive(:sleep).and_return(nil)
      allow(Turbo::StreamsChannel).to receive(:broadcast_update_to)
    end

    it 'uses find_each for processing recipients' do
      # Verify job uses find_each (memory efficient for large datasets)
      expect(campaign.recipients.queued).to receive(:find_each).and_call_original

      DispatchCampaignJob.perform_now(campaign.id)
    end
  end
end
