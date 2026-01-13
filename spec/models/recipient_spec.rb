require 'rails_helper'

RSpec.describe Recipient, type: :model do
  subject { build(:recipient) }

  describe 'Validations' do
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_inclusion_of(:status).in_array(%w[queued sent failed]) }
    it { is_expected.to allow_value("test@example.com").for(:email) }
    it { is_expected.not_to allow_value("invalid-email").for(:email) }
  end

  describe 'Associations' do
    it { is_expected.to belong_to(:campaign) }
  end
end
