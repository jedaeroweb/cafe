class Users::OmniauthCallbacksController < ApplicationController
  include OmniConcern

  # OmniAuth 미들웨어가 처리하지 않은 요청 (설정되지 않은 서비스 등)
  def passthru
    render status: :not_found, plain: 'Not found. Authentication passthru.'
  end

  def failure
    strategy = request.env['omniauth.error.strategy']
    reason = request.env['omniauth.error.type'].to_s.humanize
    redirect_to new_user_session_path,
                alert: t('auth.omniauth_failure', kind: OmniAuth::Utils.camelize(strategy&.name.to_s), reason: reason)
  end
end
