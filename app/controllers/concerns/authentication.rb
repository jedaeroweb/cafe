# Rails 기본 인증 (rails generate authentication 의 구조). 화면별 접근 권한은 CanCan 이 맡는다
module Authentication
  extend ActiveSupport::Concern

  included do
    helper_method :current_user, :user_signed_in?, :current_admin, :admin_signed_in?
  end

  private

  def current_user
    resume_session&.user
  end

  def user_signed_in?
    current_user.present?
  end

  # UserAdmin 이 있는 회원이 관리자다. 권한을 해제하면 바로 관리자 화면을 쓸 수 없다
  def current_admin
    current_user if current_user&.admin?
  end

  def admin_signed_in?
    current_admin.present?
  end

  def resume_session
    Current.session ||= find_session_by_cookie
  end

  def find_session_by_cookie
    Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]
  end

  def require_authentication
    return if user_signed_in?

    session[:return_to_after_authenticating] = request.fullpath if request.get?
    redirect_to new_user_session_path, alert: t('auth.unauthenticated')
  end

  def redirect_if_authenticated
    redirect_to order_screen_path, alert: t('auth.already_authenticated') if user_signed_in?
  end

  def after_authentication_path
    session.delete(:return_to_after_authenticating) || order_screen_path
  end

  # 이전 로그인의 branch_id 등이 남지 않도록 세션을 비우고 시작한다
  def start_new_session_for(user)
    keep = session.to_hash.slice('locale', 'return_to_after_authenticating')
    Current.session&.destroy
    reset_session
    session.update(keep)

    # user_agent 는 길이 제한이 없는 값이므로 컬럼 크기에 맞춰 자른다
    Current.session = user.sessions.create!(user_agent: request.user_agent.to_s.first(255), ip_address: request.remote_ip)
    cookies.signed[:session_id] = { value: Current.session.id, httponly: true, same_site: :lax }
  end

  # 관리자 화면은 본인 지점에서 시작한다
  def start_admin_session_for(user)
    session[:branch_id] = user.branch_id if user.admin?
  end

  def terminate_session
    resume_session&.destroy
    Current.session = nil
    cookies.delete(:session_id)
    reset_session
  end
end
