require 'rails_helper'

RSpec.describe DispatchCampaignJob, type: :job do
  let(:campaign) { create(:campaign, :with_recipients, status: 'pending') }

  describe '#perform' do
    it 'updates campaign status to completed' do
      DispatchCampaignJob.perform_now(campaign.id)
      expect(campaign.reload.status).to eq('completed')
    end

    it 'updates recipient statuses' do
      # Allow all broadcast calls (we'll just check final state)
      allow(Turbo::StreamsChannel).to receive(:broadcast_update_to)

      DispatchCampaignJob.perform_now(campaign.id)

      # Check that recipients are no longer queued
      expect(campaign.recipients.queued).to be_empty
      expect(campaign.recipients.sent.or(campaign.recipients.failed)).to exist
    end

    it 'updates campaign status to completed when done' do
      DispatchCampaignJob.perform_now(campaign.id)
      expect(campaign.reload.status).to eq('completed')
    end
  end
end
