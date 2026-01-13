class Campaign < ApplicationRecord
  has_many :recipients, dependent: :destroy

  validates :title, presence: true
  validates :status, inclusion: { in: %w[pending processing completed] }

  accepts_nested_attributes_for :recipients, allow_destroy: true

  def sent_count
    recipients.where(status: "sent").count
  end

  def total_count
    recipients.count
  end

  def progress_percentage
    return 0 if total_count.zero?
    (sent_count.to_f / total_count * 100).round(1)
  end
end
