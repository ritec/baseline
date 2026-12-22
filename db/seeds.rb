# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Seeding database..."

# Create pricing plans
puts "Creating pricing plans..."

Plan.find_or_create_by!(name: "Free") do |plan|
  plan.price_cents = 0
  plan.interval = "month"
  plan.features = [ "1 Organization", "5 Team Members", "Basic Features" ]
  plan.active = true
end

Plan.find_or_create_by!(name: "Starter") do |plan|
  plan.price_cents = 1900  # $19.00
  plan.interval = "month"
  plan.features = [ "3 Organizations", "20 Team Members", "All Features", "Email Support" ]
  plan.active = true
end

Plan.find_or_create_by!(name: "Pro") do |plan|
  plan.price_cents = 4900  # $49.00
  plan.interval = "month"
  plan.features = [ "Unlimited Organizations", "Unlimited Team Members", "All Features", "Priority Support", "API Access" ]
  plan.active = true
end

Plan.find_or_create_by!(name: "Enterprise") do |plan|
  plan.price_cents = 19900  # $199.00
  plan.interval = "month"
  plan.features = [ "Everything in Pro", "Custom Integrations", "Dedicated Support", "SLA", "Custom Contracts" ]
  plan.active = true
end

# Create feature flags
puts "Creating feature flags..."

FeatureFlag.find_or_create_by!(name: "new_dashboard") do |flag|
  flag.description = "New dashboard UI with improved analytics"
  flag.enabled = false
  flag.percentage = 0
end

FeatureFlag.find_or_create_by!(name: "api_access") do |flag|
  flag.description = "Enable API access for users"
  flag.enabled = true
  flag.percentage = 100
end

FeatureFlag.find_or_create_by!(name: "advanced_analytics") do |flag|
  flag.description = "Advanced analytics and reporting features"
  flag.enabled = true
  flag.percentage = 50
end

# Create demo admin user (only in development)
if Rails.env.development?
  puts "Creating demo admin user..."

  admin = User.find_or_create_by!(email_address: "admin@baseline.test") do |user|
    user.password = "password"
    user.super_admin = true
  end

  # Create demo regular user
  puts "Creating demo user..."

  demo_user = User.find_or_create_by!(email_address: "user@baseline.test") do |user|
    user.password = "password"
    user.super_admin = false
  end

  # Create demo organization
  puts "Creating demo organization..."

  org = Organization.find_or_create_by!(slug: "acme-corp") do |organization|
    organization.name = "Acme Corp"
    organization.settings = {
      "timezone" => "UTC",
      "currency" => "USD",
      "notifications_enabled" => true
    }
  end

  # Create memberships
  puts "Creating organization memberships..."

  OrganizationMembership.find_or_create_by!(user: admin, organization: org) do |membership|
    membership.role = "owner"
    membership.status = "active"
  end

  OrganizationMembership.find_or_create_by!(user: demo_user, organization: org) do |membership|
    membership.role = "member"
    membership.status = "active"
  end

  # Create demo notification
  puts "Creating demo notifications..."

  Notification.find_or_create_by!(
    user: demo_user,
    title: "Welcome to Baseline!"
  ) do |notification|
    notification.body = "Thanks for trying Baseline. Check out the dashboard to get started."
    notification.action_url = "/dashboard"
  end

  puts "✅ Development seed data created successfully!"
  puts ""
  puts "Demo Accounts:"
  puts "  Admin: admin@baseline.test / password"
  puts "  User:  user@baseline.test / password"
  puts ""
end

puts "✅ Seed data complete!"
