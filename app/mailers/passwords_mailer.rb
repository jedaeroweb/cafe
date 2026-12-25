class PasswordsMailer < ApplicationMailer
  def reset(user)
    @user = user
    mail subject: t('auth.mailer.subject'), to: user.email
  end
end
