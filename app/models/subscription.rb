class Subscription < ApplicationRecord
  belongs_to :organization
  belongs_to :plan

  STATUSES = %w[active past_due canceled incomplete incomplete_expired trialing unpaid].freeze

  validates :status, presence: true, inclusion: { in: STATUSES }

  scope :active, -> { where(status: "active") }
  scope :trialing, -> { where(status: "trialing") }
  scope :past_due, -> { where(status: "past_due") }
  scope :canceled, -> { where(status: "canceled") }

  # Check if subscription is active
  def active?
    status == "active"
  end

  # Check if subscription is on trial
  def trialing?
    status == "trialing"
  end

  # Check if subscription has ended
  def ended?
    %w[canceled incomplete incomplete_expired].include?(status)
  end

  # Check if trial has ended
  def trial_ended?
    trial_ends_at.present? && trial_ends_at < Time.current
  end

  # Days remaining in current period
  def days_remaining
    return 0 unless current_period_end.present?
    ((current_period_end - Time.current) / 1.day).to_i
  end

  # Cancel subscription
  def cancel!
    update(status: "canceled")
  end
end
