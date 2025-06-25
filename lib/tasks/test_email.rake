namespace :email do
  desc "Test email configuration by sending a test email"
  task test: :environment do
    puts "Testing email configuration..."
    
    # Check if we have a user to send to
    user = User.first
    unless user
      puts "No users found in the database. Please create a user first."
      exit 1
    end
    
    puts "Sending test email to: #{user.email}"
    
    begin
      ApplicationMailer.welcome_email(user, "test_password_123").deliver_now
      puts "✅ Email sent successfully!"
      puts "Check your email at: #{user.email}"
    rescue => e
      puts "❌ Failed to send email: #{e.message}"
      puts "Error details: #{e.backtrace.first}"
      puts ""
      puts "Please check your Mailgun configuration:"
      puts "- MAILGUN_DOMAIN: #{ENV['MAILGUN_DOMAIN'] || 'NOT SET'}"
      puts "- MAILGUN_USERNAME: #{ENV['MAILGUN_USERNAME'] || 'NOT SET'}"
      puts "- MAILGUN_PASSWORD: #{ENV['MAILGUN_PASSWORD'] ? 'SET' : 'NOT SET'}"
      puts "- MAIL_FROM: #{ENV['MAIL_FROM'] || 'NOT SET'}"
    end
  end
  
  desc "Test quote email functionality"
  task test_quote: :environment do
    puts "Testing quote email functionality..."
    
    quote = Quote.first
    unless quote
      puts "No quotes found in the database. Please create a quote first."
      exit 1
    end
    
    puts "Sending quote approved email for quote: #{quote.reference_number}"
    
    begin
      QuoteMailer.quote_approved(quote).deliver_now
      puts "✅ Quote approved email sent successfully!"
      puts "Check your email at: #{quote.user.email}"
    rescue => e
      puts "❌ Failed to send quote email: #{e.message}"
      puts "Error details: #{e.backtrace.first}"
    end
  end

  desc "Test quote received email (customer confirmation)"
  task test_quote_received: :environment do
    puts "Testing quote received email functionality..."
    
    quote = Quote.first
    unless quote
      puts "No quotes found in the database. Please create a quote first."
      exit 1
    end
    
    puts "Sending quote received email for quote: #{quote.reference_number}"
    puts "Customer email: #{quote.user.email}"
    
    begin
      QuoteMailer.quote_received(quote).deliver_now
      puts "✅ Quote received email sent successfully!"
      puts "Check your email at: #{quote.user.email}"
    rescue => e
      puts "❌ Failed to send quote received email: #{e.message}"
      puts "Error details: #{e.backtrace.first}"
    end
  end

  desc "Test quote notification email (seller notification)"
  task test_quote_notification: :environment do
    puts "Testing quote notification email functionality..."
    
    quote = Quote.first
    unless quote
      puts "No quotes found in the database. Please create a quote first."
      exit 1
    end
    
    unless quote.user.assigned_seller.present?
      puts "No assigned seller found for user: #{quote.user.email}"
      puts "Please set an assigned_seller email in the admin panel."
      exit 1
    end
    
    puts "Sending quote notification email for quote: #{quote.reference_number}"
    puts "Seller email: #{quote.user.assigned_seller}"
    
    begin
      QuoteMailer.quote_notification(quote).deliver_now
      puts "✅ Quote notification email sent successfully!"
      puts "Check your email at: #{quote.user.assigned_seller}"
      puts "CSV attachment should be included: cotizacion_#{quote.reference_number}.csv"
    rescue => e
      puts "❌ Failed to send quote notification email: #{e.message}"
      puts "Error details: #{e.backtrace.first}"
    end
  end

  desc "Test all quote email types"
  task test_all_quotes: :environment do
    puts "Testing all quote email types..."
    
    quote = Quote.first
    unless quote
      puts "No quotes found in the database. Please create a quote first."
      exit 1
    end
    
    puts "Quote: #{quote.reference_number}"
    puts "Customer: #{quote.user.email}"
    puts "Assigned Seller: #{quote.user.assigned_seller || 'None'}"
    puts ""
    
    # Test quote received email
    puts "1. Testing quote received email..."
    begin
      QuoteMailer.quote_received(quote).deliver_now
      puts "   ✅ Quote received email sent successfully!"
    rescue => e
      puts "   ❌ Failed to send quote received email: #{e.message}"
    end
    
    # Test quote notification email (if seller assigned)
    if quote.user.assigned_seller.present?
      puts "2. Testing quote notification email..."
      begin
        QuoteMailer.quote_notification(quote).deliver_now
        puts "   ✅ Quote notification email sent successfully!"
      rescue => e
        puts "   ❌ Failed to send quote notification email: #{e.message}"
      end
    else
      puts "2. Skipping quote notification email (no assigned seller)"
    end
    
    # Test quote approved email
    puts "3. Testing quote approved email..."
    begin
      QuoteMailer.quote_approved(quote).deliver_now
      puts "   ✅ Quote approved email sent successfully!"
    rescue => e
      puts "   ❌ Failed to send quote approved email: #{e.message}"
    end
    
    puts ""
    puts "All quote email tests completed!"
  end

  desc "Test quote creation without email configuration"
  task test_quote_creation: :environment do
    puts "Testing quote creation without email configuration..."
    
    user = User.first
    unless user
      puts "No users found in the database. Please create a user first."
      exit 1
    end
    
    # Create a cart with some items if it doesn't exist
    cart = user.cart || user.create_cart
    
    if cart.cart_items.empty?
      # Add a test product to cart
      product = Product.first
      unless product
        puts "No products found in the database. Please create a product first."
        exit 1
      end
      
      cart.cart_items.create!(product: product, quantity: 2)
      puts "Added test product to cart: #{product.sku}"
    end
    
    puts "User: #{user.email}"
    puts "Cart items: #{cart.cart_items.count}"
    puts "Company profile: #{user.company_profile ? 'Present' : 'Missing'}"
    puts ""
    
    # Test the email sending method directly
    puts "Testing email sending with error handling..."
    
    # Create a test quote
    quote = user.quotes.create!(
      company_profile: user.company_profile || user.create_company_profile!(
        company_name: "Test Company",
        contact_name: "Test Contact",
        email: user.email,
        phone: "123-456-7890",
        address: "Test Address",
        city: "Test City",
        state: "Test State",
        zip_code: "12345",
        country: "Test Country"
      ),
      status: :submitted,
      notes: "Test quote for email testing"
    )
    
    # Add a quote item
    product = Product.first
    quote.quote_items.create!(product: product, quantity: 1)
    
    puts "Created test quote: #{quote.reference_number}"
    
    # Test email sending
    begin
      puts "Testing quote received email..."
      QuoteMailer.quote_received(quote).deliver_now
      puts "   ✅ Quote received email sent successfully!"
    rescue => e
      puts "   ❌ Failed to send quote received email: #{e.message}"
      puts "   This is expected if email settings are not configured."
    end
    
    if user.assigned_seller.present?
      begin
        puts "Testing quote notification email..."
        QuoteMailer.quote_notification(quote).deliver_now
        puts "   ✅ Quote notification email sent successfully!"
      rescue => e
        puts "   ❌ Failed to send quote notification email: #{e.message}"
        puts "   This is expected if email settings are not configured."
      end
    else
      puts "Skipping quote notification email (no assigned seller)"
    end
    
    puts ""
    puts "✅ Quote creation test completed successfully!"
    puts "Quote was created even if emails failed to send."
    puts "Quote reference: #{quote.reference_number}"
  end
end 