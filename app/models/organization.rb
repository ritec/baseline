class Organization < ApplicationRecord
  has_many :organization_memberships, dependent: :destroy
  has_many :users, through: :organization_memberships
  has_many :subscriptions, dependent: :destroy
  has_one :active_subscription, -> { where(status: "active") }, class_name: "Subscription"
  has_many :api_tokens, dependent: :destroy

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true, format: { with: /\A[a-z0-9\-]+\z/ }

  before_validation :generate_slug, on: :create

  # Get all owners of this organization
  def owners
    users.joins(:organization_memberships).where(organization_memberships: { role: "owner", organization_id: id })
  end

  # Get all admins of this organization
  def admins
    users.joins(:organization_memberships).where(organization_memberships: { role: [ "owner", "admin" ], organization_id: id })
  end

  # Check if organization has an active subscription
  def subscribed?
    active_subscription.present?
  end

  # Get current plan
  def current_plan
    active_subscription&.plan
  end

  private

  def generate_slug
    return if slug.present?

    base_slug = name.parameterize
    candidate_slug = base_slug
    counter = 1

    while Organization.exists?(slug: candidate_slug)
      candidate_slug = "#{base_slug}-#{counter}"
      counter += 1
    end

    self.slug = candidate_slug
  end
end
