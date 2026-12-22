# Baseline

**Baseline** is a modern Rails 8 application template designed to give you a solid foundation for building SaaS applications. It comes pre-configured with essential features that most web applications need, allowing you to focus on building your unique product features instead of reinventing the wheel.

## Features

### Authentication & Authorization
- Built-in Rails 8 authentication system
- Session management with device tracking
- Password reset functionality
- Role-based access control (Owner, Admin, Member)
- Super admin functionality for platform management

### Multi-tenancy
- Organization-based multi-tenancy
- Automatic slug generation for organizations
- User membership management
- Flexible role assignment per organization
- Organization switching capability

### Payments & Subscriptions
- Stripe integration ready
- Subscription management
- Multiple pricing plans support
- Trial period handling
- Subscription status tracking

### Notifications
- In-app notification system
- Polymorphic notification support
- Read/unread status tracking
- Bulk notification actions

### Feature Flags
- Toggle features on/off globally
- Percentage-based rollout support
- User-specific feature enablement
- Easy feature flag management through admin panel

### Audit Logging
- Comprehensive audit trail
- Track user actions and changes
- IP address and user agent logging
- Polymorphic auditable records

### Admin Dashboard
- Super admin access control
- User management
- Feature flag management
- Organization overview
- Audit log viewing

### API Support
- RESTful API endpoints
- Token-based API authentication
- API token management
- Expirable tokens with usage tracking

### Modern Stack
- Rails 8.1
- PostgreSQL database
- TailwindCSS for styling
- Hotwire (Turbo & Stimulus)
- Solid Queue for background jobs
- Solid Cache for caching
- Solid Cable for WebSockets

## Requirements

- Ruby 3.3.6 or higher
- PostgreSQL 12 or higher
- Node.js 18 or higher (for asset compilation)
- Redis (optional, for production caching)

## Getting Started

### 1. Clone and Setup

```bash
git clone <your-repo-url>
cd baseline
bundle install
```

### 2. Database Setup

```bash
# Create and setup the database
bin/rails db:create db:migrate db:seed

# Or use the setup script
bin/setup
```

### 3. Environment Variables

Copy the example environment file and configure your settings:

```bash
cp .env.example .env
```

Required environment variables:
- `DATABASE_URL` - PostgreSQL connection string
- `STRIPE_PUBLISHABLE_KEY` - Stripe publishable key
- `STRIPE_SECRET_KEY` - Stripe secret key
- `STRIPE_WEBHOOK_SECRET` - Stripe webhook signing secret

### 4. Start the Development Server

```bash
bin/dev
```

This will start:
- Rails server on http://localhost:3000
- TailwindCSS compiler in watch mode

### 5. Create Your First Admin User

```bash
bin/rails console
> User.create!(email_address: 'admin@example.com', password: 'password', super_admin: true)
```

## Project Structure

```
app/
├── controllers/
│   ├── admin/              # Admin area controllers
│   ├── api/                # API controllers
│   ├── concerns/           # Controller concerns
│   │   ├── authentication.rb
│   │   ├── organization_scoped.rb
│   │   └── admin_access.rb
│   └── ...
├── models/
│   ├── user.rb
│   ├── organization.rb
│   ├── organization_membership.rb
│   ├── subscription.rb
│   ├── plan.rb
│   ├── notification.rb
│   ├── feature_flag.rb
│   ├── audit_log.rb
│   └── api_token.rb
└── views/
    ├── layouts/
    ├── dashboard/
    ├── organizations/
    ├── notifications/
    └── admin/
```

## Key Concepts

### Organizations

Organizations are the core of multi-tenancy in Baseline. Users can belong to multiple organizations with different roles:

- **Owner**: Full control over the organization
- **Admin**: Administrative access without billing
- **Member**: Basic access to organization resources

### Feature Flags

Feature flags allow you to:
- Enable/disable features without deploying
- Gradually roll out features to a percentage of users
- Test features with specific users or organizations

Example usage:

```ruby
# Check if a feature is enabled
if FeatureFlag.enabled?('new_dashboard', current_user)
  # Show new dashboard
else
  # Show old dashboard
end
```

### Audit Logging

All important actions can be logged for compliance and debugging:

```ruby
AuditLog.log(
  user: current_user,
  auditable: @organization,
  action: 'update',
  changes: @organization.previous_changes,
  request: request
)
```

### API Tokens

Users can generate API tokens to access the API:

```ruby
token = current_user.api_tokens.create!(
  name: 'Mobile App',
  organization: current_organization,
  expires_at: 90.days.from_now
)
```

## Testing

```bash
# Run all tests
bin/rails test

# Run specific test file
bin/rails test test/models/user_test.rb

# Run system tests
bin/rails test:system
```

## Deployment

Baseline is configured to deploy with Kamal (Rails 8 default). Configuration is in `config/deploy.yml`.

### Deploy to Production

```bash
kamal setup
kamal deploy
```

### Environment Setup

Make sure to set the following on your production server:
- Database credentials
- SECRET_KEY_BASE
- Stripe API keys
- Any other environment-specific variables

## Customization

### Adding Your Own Features

1. Use Rails generators to create new resources
2. Add appropriate scoping to organization if needed
3. Update permissions in controllers
4. Add routes

### Customizing the UI

Baseline uses TailwindCSS. Customize the design by:
- Modifying `app/assets/tailwind/application.css`
- Updating view templates
- Adding custom Stimulus controllers in `app/javascript/controllers/`

### Changing the Name

To rebrand Baseline:

1. Update `config/application.rb` - change `Baseline` module name
2. Update database names in `config/database.yml`
3. Search and replace "Baseline" throughout the codebase
4. Update this README

## Contributing

This is a template project. Feel free to fork and customize it for your needs!

## License

MIT License - feel free to use this template for any purpose.

## Support

For issues and questions, please open an issue on the GitHub repository.

---

Built with Rails 8 • Made for SaaS builders

## Status (Dec 2026)

Sign-in, the dashboard, notifications and the admin users and feature-flag pages work. Still to build: organization pages (the controller actions are empty), the member and settings screens, admin organizations and audit logs (routes exist but their controllers don't), sign-up, and the Stripe checkout flow.

Production reads `SECRET_KEY_BASE`. The old `config/master.key` was committed to this public repository, so the encrypted credentials were removed and must not be reused.

## Running it on an iPhone

This is an installable web app (PWA). Once it's deployed on HTTPS:

1. Open the site in Safari on the iPhone.
2. Tap Share, then **Add to Home Screen**.
3. It opens full screen from its own icon, like a native app.

iOS 16.4 or later is supported. A native App Store build would wrap the same Rails app with
Hotwire Native, which needs a Mac with Xcode and an Apple Developer account ($99/year)
for TestFlight or the App Store. A free Apple ID can install it on your own phone from
Xcode, but that build stops opening after 7 days.

## Bot protection

There's no public sign-up yet. Sign-in and password reset are rate limited per IP address (10 tries every 3 minutes) with Rails' built-in `rate_limit`, which the Rails authentication generator adds. When you add sign-up, give it a rate limit, a hidden honeypot field and Cloudflare Turnstile, the same way the other projects do.
