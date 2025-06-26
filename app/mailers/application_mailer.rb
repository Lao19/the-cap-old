class ApplicationMailer < ActionMailer::Base
  default from: ENV['MAIL_FROM'] || "noreply@thecap.com"
  layout "mailer"

  def welcome_email(user, temp_password)
    @user = user
    @temp_password = temp_password
    mail(to: @user.email, subject: "¡Bienvenido a The Cap - ¡Tu cuenta ha sido aprobada!")
  end
end
