class CampaignsController < ApplicationController
  before_action :set_campaign, only: [ :show, :edit, :update, :destroy, :start_campaign ]

  def index
    @campaigns = Campaign.includes(:recipients).order(created_at: :desc)
  end

  def show
  end

  def new
    @campaign = Campaign.new
    3.times { @campaign.recipients.build }
  end

  def create
    @campaign = Campaign.new(campaign_params)

    if @campaign.save
      redirect_to @campaign, notice: "Campaign was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @campaign.update(campaign_params)
      redirect_to @campaign, notice: "Campaign was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @campaign.destroy
    redirect_to campaigns_url, notice: "Campaign was successfully deleted."
  end

  def start_campaign
    if @campaign.status == "pending"
      DispatchCampaignJob.perform_later(@campaign.id)
      redirect_to @campaign, notice: "Campaign dispatch started."
    else
      redirect_to @campaign, alert: "Campaign cannot be dispatched."
    end
  end

  private

  def set_campaign
    @campaign = Campaign.find(params[:id])
  end

  def campaign_params
    params.require(:campaign).permit(
      :title,
      recipients_attributes: [ :id, :name, :email, :_destroy ]
    )
  end
end
