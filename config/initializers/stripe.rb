# Stripe configuration
# Documentation: https://stripe.com/docs/api

Rails.configuration.stripe = {
  publishable_key: ENV.fetch('STRIPE_PUBLISHABLE_KEY', 'pk_test_placeholder'),
  secret_key: ENV.fetch('STRIPE_SECRET_KEY', 'sk_test_placeholder'),
  webhook_secret: ENV.fetch('STRIPE_WEBHOOK_SECRET', 'whsec_placeholder')
}

Stripe.api_key = Rails.configuration.stripe[:secret_key]
