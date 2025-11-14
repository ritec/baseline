class FeatureFlag < ApplicationRecord
  validates :name, presence: true, uniqueness: true
  validates :percentage, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true

  scope :enabled, -> { where(enabled: true) }
  scope :disabled, -> { where(enabled: false) }

  # Check if a feature is enabled for a specific user or entity
  def enabled_for?(entity = nil)
    return false unless enabled?

    # If no percentage rollout, it's enabled for everyone
    return true if percentage.nil? || percentage == 100

    # If percentage is 0, it's disabled for everyone
    return false if percentage == 0

    # Use entity's ID for consistent rollout
    if entity.respond_to?(:id)
      entity_id = entity.id
      (entity_id % 100) < percentage
    else
      # Random rollout if no entity
      rand(100) < percentage
    end
  end

  # Class method to check if a feature is enabled
  def self.enabled?(feature_name, entity = nil)
    flag = find_by(name: feature_name)
    flag&.enabled_for?(entity) || false
  end
end
