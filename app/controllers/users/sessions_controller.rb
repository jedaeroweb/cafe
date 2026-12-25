class Users::SessionsController < ApplicationController
  before_action :redirect_if_authenticated, only: [:new, :create]
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to new_user_session_path, alert: t('auth.too_many_requests') }

  def new
    @user = User.new
  end

  def create
    email, password = params.permit(user: [:email, :password]).fetch(:user, {}).values_at(:email, :password).map(&:to_s)

    if (user = User.authenticate_by(email: email, password: password))
      start_new_session_for(user)
      start_admin_session_for(user)
      redirect_to after_authentication_path, notice: t('auth.signed_in')
    else
      @user = User.new(email: email)
      flash.now[:alert] = t('auth.invalid')
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    terminate_session
    path = I18n.locale == I18n.default_locale ? new_user_session_path : new_user_session_path(locale: I18n.locale)
    redirect_to path, notice: t('auth.signed_out'), status: :see_other
  end
end
