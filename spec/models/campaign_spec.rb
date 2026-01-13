require 'rails_helper'

RSpec.describe Campaign, type: :model do
  subject { build(:campaign) }

  describe 'Validations' do
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_inclusion_of(:status).in_array(%w[pending processing completed]) }
  end

  describe 'Associations' do
    it { is_expected.to have_many(:recipients).dependent(:destroy) }
  end

  describe 'Methods' do
    let(:campaign) { create(:campaign) }
    let(:sent_recipients) { create_list(:recipient, 3, campaign: campaign, status: 'sent') }
    let(:queued_recipients) { create_list(:recipient, 2, campaign: campaign, status: 'queued') }

    describe '#sent_count' do
      it 'returns count of sent recipients' do
        sent_recipients
        expect(campaign.sent_count).to eq(3)
      end
    end

    describe '#total_count' do
      it 'returns total count of recipients' do
        sent_recipients + queued_recipients
        expect(campaign.total_count).to eq(5)
      end
    end

    describe '#progress_percentage' do
      it 'calculates correct percentage' do
        sent_recipients + queued_recipients
        expect(campaign.progress_percentage).to eq(60.0)
      end

      it 'returns 0 when no recipients' do
        expect(campaign.progress_percentage).to eq(0)
      end
    end
  end
end
