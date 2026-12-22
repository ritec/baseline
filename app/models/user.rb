class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :organization_memberships, dependent: :destroy
  has_many :organizations, through: :organization_memberships
  has_many :notifications, dependent: :destroy
  has_many :audit_logs, dependent: :nullify
  has_many :api_tokens, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  # Returns the user's primary organization (first one they joined)
  def primary_organization
    organizations.order(:created_at).first
  end

  # Check if user is admin of any organization
  def admin_of?(organization)
    organization_memberships.find_by(organization: organization, role: "admin").present?
  end

  # Check if user is owner of any organization
  def owner_of?(organization)
    organization_memberships.find_by(organization: organization, role: "owner").present?
  end

  # Get unread notifications count
  def unread_notifications_count
    notifications.where(read_at: nil).count
  end

  # Check if user is a super admin
  def admin?
    super_admin?
  end
end
