class DispatchCampaignJob < ApplicationJob
  queue_as :default

  def perform(campaign_id)
    campaign = Campaign.find(campaign_id)
    campaign.update!(status: "processing")

    campaign.recipients.queued.find_each do |recipient|
      # Simulate sending with random delay
      sleep(rand(1..3))

      # Randomly fail 10% of the time to simulate real-world failures
      if rand < 0.1
        recipient.update!(status: "failed")
      else
        recipient.update!(status: "sent")
      end

      # Broadcast update for real-time UI (for both sent and failed)
      Rails.logger.info " Broadcasting update for recipient_#{recipient.id} with status: #{recipient.status}"
      Turbo::StreamsChannel.broadcast_update_to(
        "recipient_#{recipient.id}",
        target: "recipient_#{recipient.id}",
        partial: "recipients/recipient",
        locals: { recipient: recipient }
      )

      # Update campaign progress
      Rails.logger.info " Broadcasting progress update for campaign_#{campaign.id}"
      Turbo::StreamsChannel.broadcast_update_to(
        "campaign_#{campaign.id}",
        target: "campaign_#{campaign.id}_progress",
        partial: "campaigns/progress",
        locals: { campaign: campaign.reload }
      )
    end

    campaign.update!(status: "completed")

    # Final campaign update
    Rails.logger.info " Broadcasting final status update for campaign_#{campaign.id}"
    Turbo::StreamsChannel.broadcast_update_to(
      "campaign_#{campaign.id}",
      target: "campaign_#{campaign.id}_status",
      partial: "campaigns/status",
      locals: { campaign: campaign }
    )
  end
end
