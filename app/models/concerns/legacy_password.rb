# Devise 로 만든 비밀번호(비밀번호 뒤에 pepper 를 붙여 해시)도 로그인할 수 있게 하고, 성공하면 Rails 기본 방식으로 다시 저장한다.
# 모든 회원의 비밀번호가 바뀐 뒤에는 이 파일을 지워도 된다
module LegacyPassword
  extend ActiveSupport::Concern

  # 예전 devise.rb 의 config.pepper. 값을 바꾸면 아직 전환되지 않은 회원이 로그인할 수 없다
  PEPPER = '6d138eac1aebdfca0b9c931a59f79ceec581e5d8ec39c9889c2e6140c78c3b7f7ebe0d40232374ea777453c321f0bc7b6130a9eb0e4c5c3900e3bb3992bdebb8'.freeze

  def authenticate_password(password)
    super || authenticate_legacy_password(password)
  end

  private

  def authenticate_legacy_password(password)
    return false if password.blank? || password_digest.blank?
    return false unless BCrypt::Password.new(password_digest).is_password?("#{password}#{PEPPER}")

    self.password = password
    update_column(:password_digest, password_digest)
    self
  end
end
