# Environment Variables Configuration

This document outlines the environment variables required for the application to function properly.

## Mailgun SMTP Configuration

The application uses Mailgun for sending emails. You need to configure the following environment variables:

### Development Environment
```bash
# Mailgun SMTP Settings
MAILGUN_DOMAIN=your-domain.mailgun.org
MAILGUN_USERNAME=postmaster@your-domain.mailgun.org
MAILGUN_PASSWORD=your-mailgun-password

# Email Configuration
MAIL_FROM=noreply@your-domain.com
```

### Production Environment
```bash
# Mailgun SMTP Settings
MAILGUN_DOMAIN=your-domain.mailgun.org
MAILGUN_USERNAME=postmaster@your-domain.mailgun.org
MAILGUN_PASSWORD=your-mailgun-password

# Application Configuration
APP_HOST=your-app-domain.com

# Email Configuration
MAIL_FROM=noreply@your-domain.com
```

## How to Set Environment Variables

### Development (using .env file)
1. Create a `.env` file in your project root
2. Add the variables above to the file
3. Install the dotenv-rails gem: `bundle install`
4. Restart your Rails server

### Production
Set these as environment variables on your production server or hosting platform.

## Mailgun Setup Instructions

1. Sign up for a Mailgun account at https://www.mailgun.com/
2. Add and verify your domain
3. Go to the "Sending" section in your Mailgun dashboard
4. Copy the SMTP credentials:
   - Domain: Your verified domain
   - Username: Usually `postmaster@your-domain.mailgun.org`
   - Password: The SMTP password provided by Mailgun

## Email Functionality

The application sends several types of emails:

### 1. Welcome Email
- **Triggered**: When a user application is approved
- **Recipient**: New customer
- **Content**: Welcome message with temporary password

### 2. Quote Received Email (Customer)
- **Triggered**: When a customer creates a quote
- **Recipient**: Customer who submitted the quote
- **Content**: Confirmation that quote was received and is being reviewed

### 3. Quote Notification Email (Seller)
- **Triggered**: When a customer creates a quote (if assigned seller exists)
- **Recipient**: Assigned seller (from user.assigned_seller field)
- **Content**: Quote details with CSV attachment for easy processing

### 4. Quote Approved Email
- **Triggered**: When admin approves a quote
- **Recipient**: Customer
- **Content**: Quote approval with pricing details

### 5. Quote Rejected Email
- **Triggered**: When admin rejects a quote
- **Recipient**: Customer
- **Content**: Quote rejection notification

## Important: Quote Creation Works Without Email Configuration

**✅ Quote creation will always succeed, even if email settings are not configured!**

The application has been designed with robust error handling:

- **Quote creation is independent** of email functionality
- **Email failures are logged** but don't prevent quote creation
- **Users can create quotes** even without proper email setup
- **Emails will be sent** once email configuration is properly set up

This ensures that your business operations continue even if there are temporary email issues.

## Testing Email Configuration

You can test the email configuration using the provided Rake tasks:

```bash
# Test basic email functionality
rails email:test

# Test specific quote email types
rails email:test_quote_received
rails email:test_quote_notification
rails email:test_quote

# Test all quote email types at once
rails email:test_all_quotes

# Test quote creation without email configuration
rails email:test_quote_creation
```

Or test manually in Rails console:

```bash
# In Rails console
rails console

# Test welcome email
ApplicationMailer.welcome_email(User.first, "temp_password").deliver_now

# Test quote emails
quote = Quote.first
QuoteMailer.quote_received(quote).deliver_now
QuoteMailer.quote_notification(quote).deliver_now
```

## Setting Up Assigned Sellers

To enable seller notifications:

1. Go to Admin Panel → Users
2. Edit a customer user
3. Set the "Assigned Seller" field to the seller's email address
4. Save the user

When quotes are created by customers with assigned sellers, the seller will automatically receive notification emails with CSV attachments.

## Security Notes

- Never commit your actual Mailgun credentials to version control
- Use different domains for development and production
- Consider using Rails credentials for production secrets
- The `.env` file should be added to `.gitignore`

## Troubleshooting

### Common Issues

1. **Authentication failed**: Check your Mailgun username and password
2. **Domain not verified**: Make sure your domain is verified in Mailgun
3. **Port issues**: Mailgun uses port 587 for SMTP
4. **SSL/TLS**: Make sure `enable_starttls_auto: true` is set
5. **No seller notifications**: Check if `assigned_seller` field is set for the customer

### Email Configuration Issues

**If emails are not being sent:**

1. **Check environment variables** are properly set
2. **Verify Mailgun credentials** are correct
3. **Check Rails logs** for email error messages
4. **Test with rake task**: `rails email:test_quote_creation`

**Remember**: Quote creation will still work even if emails fail to send. The application logs email errors but continues normal operation.

### Debug Mode

To see detailed SMTP communication, you can temporarily enable debug mode in development:

```ruby
# In config/environments/development.rb
config.action_mailer.smtp_settings = {
  # ... other settings ...
  enable_starttls_auto: true,
  debug_output: $stdout  # Add this line for debugging
}
``` 