class AuditLog < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :auditable, polymorphic: true, optional: true

  validates :action, presence: true

  scope :recent, -> { order(created_at: :desc) }
  scope :by_user, ->(user) { where(user: user) }
  scope :by_action, ->(action) { where(action: action) }

  # Common actions
  ACTIONS = %w[create update destroy login logout].freeze

  # Create an audit log entry
  def self.log(user:, auditable:, action:, changes: {}, request: nil)
    create(
      user: user,
      auditable: auditable,
      action: action,
      change_data: changes,
      ip_address: request&.remote_ip,
      user_agent: request&.user_agent
    )
  end
end
