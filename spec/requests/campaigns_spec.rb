require 'rails_helper'

RSpec.describe CampaignsController, type: :request do
  describe "GET /campaigns" do
    it "returns a successful response" do
      get campaigns_path
      expect(response).to be_successful
    end

    it "displays campaigns" do
      campaign = create(:campaign, title: "Test Campaign")
      get campaigns_path
      expect(response.body).to include("Test Campaign")
    end
  end

  describe "POST /campaigns" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          campaign: {
            title: "New Campaign",
            recipients_attributes: [
              { name: "John Doe", email: "john@example.com" },
              { name: "Jane Smith", email: "jane@example.com" }
            ]
          }
        }
      end

      it "creates a new campaign" do
        expect {
          post campaigns_path, params: valid_params
        }.to change(Campaign, :count).by(1)
      end

      it "creates recipients" do
        expect {
          post campaigns_path, params: valid_params
        }.to change(Recipient, :count).by(2)
      end

      it "redirects to the campaign" do
        post campaigns_path, params: valid_params
        expect(response).to redirect_to(Campaign.last)
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) do
        {
          campaign: {
            title: "",
            recipients_attributes: [
              { name: "", email: "invalid-email" }
            ]
          }
        }
      end

      it "does not create a campaign" do
        expect {
          post campaigns_path, params: invalid_params
        }.not_to change(Campaign, :count)
      end

      it "returns a successful response (renders new form)" do
        post campaigns_path, params: invalid_params
        expect(response).to be_successful
      end
    end
  end

  describe "POST /campaigns/:id/start_campaign" do
    let(:campaign) { create(:campaign, :with_recipients, status: 'pending') }

    it "enqueues the DispatchCampaignJob" do
      expect {
        post start_campaign_campaign_path(campaign)
      }.to have_enqueued_job(DispatchCampaignJob).with(campaign.id)
    end

    it "redirects to the campaign" do
      post start_campaign_campaign_path(campaign)
      expect(response).to redirect_to(campaign)
    end

    context "when campaign is not pending" do
      let(:campaign) { create(:campaign, status: 'processing') }

      it "does not enqueue the job" do
        expect {
          post start_campaign_campaign_path(campaign)
        }.not_to have_enqueued_job(DispatchCampaignJob)
      end
    end
  end
end
