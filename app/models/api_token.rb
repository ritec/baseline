class ApiToken < ApplicationRecord
  belongs_to :user
  belongs_to :organization

  validates :name, presence: true
  validates :token, presence: true, uniqueness: true

  before_validation :generate_token, on: :create

  scope :active, -> { where('expires_at IS NULL OR expires_at > ?', Time.current) }
  scope :expired, -> { where('expires_at <= ?', Time.current) }

  # Check if token is expired
  def expired?
    expires_at.present? && expires_at < Time.current
  end

  # Check if token is active
  def active?
    !expired?
  end

  # Update last used timestamp
  def record_usage!
    update_column(:last_used_at, Time.current)
  end

  # Revoke token by setting expiration to now
  def revoke!
    update(expires_at: Time.current)
  end

  private

  def generate_token
    self.token ||= SecureRandom.hex(32)
  end
end
