class Plan < ApplicationRecord
  has_many :subscriptions, dependent: :restrict_with_error

  INTERVALS = %w[month year].freeze

  validates :name, presence: true, uniqueness: true
  validates :price_cents, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :interval, presence: true, inclusion: { in: INTERVALS }

  scope :active, -> { where(active: true) }
  scope :monthly, -> { where(interval: 'month') }
  scope :yearly, -> { where(interval: 'year') }

  # Get price in dollars
  def price
    price_cents / 100.0
  end

  # Get price formatted as currency
  def formatted_price
    "$#{sprintf('%.2f', price)}"
  end

  # Check if plan has a feature
  def has_feature?(feature_name)
    return false if features.nil?
    features.include?(feature_name)
  end
end
