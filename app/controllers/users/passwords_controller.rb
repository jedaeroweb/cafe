class Users::PasswordsController < ApplicationController
  before_action :redirect_if_authenticated
  before_action :set_user_by_token, only: [:edit, :update]
  rate_limit to: 10, within: 3.minutes, only: :create,
             with: -> { redirect_to new_user_password_path, alert: t('auth.too_many_requests') }

  def new
  end

  def create
    email = params.permit(user: [:email]).dig(:user, :email)
    user = User.find_by(email: email) if email.present?
    PasswordsMailer.reset(user).deliver_later if user

    # 가입 여부가 드러나지 않도록 항상 같은 안내를 보여준다
    redirect_to new_user_session_path, notice: t('auth.password_reset_sent')
  end

  def edit
  end

  def update
    attributes = params.permit(user: [:password, :password_confirmation]).fetch(:user, {})

    if attributes[:password].blank?
      @user.errors.add(:password, :blank)
    elsif @user.update(attributes)
      @user.sessions.destroy_all
      return redirect_to new_user_session_path, notice: t('auth.password_updated')
    end
    render :edit, status: :unprocessable_content
  end

  private

  def set_user_by_token
    @token = params[:token]
    @user = User.find_by_password_reset_token!(@token)
  rescue ActiveSupport::MessageVerifier::InvalidSignature, ActiveRecord::RecordNotFound
    redirect_to new_user_password_path, alert: t('auth.password_token_invalid')
  end
end
