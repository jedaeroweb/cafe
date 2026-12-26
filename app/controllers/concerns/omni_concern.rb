module OmniConcern
  extend ActiveSupport::Concern

  def create
    auth_params = request.env['omniauth.auth']
    return redirect_to(new_user_session_path) unless auth_params

    provider = AuthenticationProvider.find_or_create_by!(name: auth_params.provider)
    authentication = provider.user_authentications.find_by(uid: auth_params.uid)

    if authentication&.user
      sign_in_and_redirect(authentication.user)
    elsif user_signed_in?
      redirect_to new_user_registration_url
    else
      create_user_and_authentication_and_sign_in(auth_params, provider)
    end
  end

  private

  def sign_in_and_redirect(user)
    start_new_session_for(user)
    start_admin_session_for(user)
    redirect_to after_authentication_path
  end

  def create_user_and_authentication_and_sign_in(auth_params, provider)
    user = User.create_from_omniauth(auth_params)
    if user.persisted?
      UserAuthentication.create_from_omniauth(auth_params, user, provider)
      sign_in_and_redirect(user)
    else
      flash[:error] = user.errors.full_messages.first
      redirect_to new_user_registration_url
    end
  end
end
