class Recipient < ApplicationRecord
  belongs_to :campaign

  validates :name, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :status, inclusion: { in: %w[queued sent failed] }

  scope :queued, -> { where(status: "queued") }
  scope :sent, -> { where(status: "sent") }
  scope :failed, -> { where(status: "failed") }
end
