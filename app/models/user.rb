class User < ApplicationRecord
  after_initialize :default_values

  include OmniauthAttributesConcern
  has_secure_password
  include LegacyPassword

  PASSWORD_MIN_LENGTH = 6

  # 정보 수정 화면에서 본인 확인에 쓰는 현재 비밀번호 (저장하지 않는다)
  attr_accessor :current_password

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates_length_of :name, within: 1..60
  validates :email, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates_uniqueness_of :email
  validates_length_of :email, within: 4..150, allow_blank: true
  validates_uniqueness_of :phone, allow_blank: true
  validates_length_of :password, minimum: PASSWORD_MIN_LENGTH, allow_nil: true

  belongs_to :branch
  has_one :point, dependent: :destroy
  has_one :user_admin, dependent: :destroy
  has_one :admin, through: :user_admin
  has_one :user_picture, -> { order id: :desc }, dependent: :destroy
  has_one :user_group, dependent: :destroy
  has_one :user_unique_number, dependent: :destroy
  has_one :group, through: :user_group
  has_one :user_point, dependent: :destroy
  has_many :orders, dependent: :nullify
  has_many :accounts, dependent: :nullify
  has_many :user_authentications, dependent: :destroy
  has_many :sessions, dependent: :destroy

  accepts_nested_attributes_for :user_picture, allow_destroy: true, :reject_if => lambda { |c| c[:picture].blank? }
  accepts_nested_attributes_for :user_authentications, allow_destroy: true

  def self.create_from_omniauth(params)
    self.__send__(params.provider, params)
  end

  # 체험용 계정. 누구나 로그인할 수 있으므로 관리자 계정은 절대 돌려주지 않는다.
  def self.demo
    email = Rails.configuration.x.demo_user_email
    return if email.blank?

    user = find_by(email: email)
    user if user && user.user_admin.nil? && user.user_admins_count.zero?
  end

  def demo?
    return false if email.blank?

    # 비밀번호가 로그인 폼에 공개된 계정(DEMO=true)도 포함한다
    [Rails.configuration.x.demo_user_email, DemoHelper.demo_account(:user, :login), DemoHelper.demo_account(:admin, :login)].include?(email)
  end

  private

  def default_values
    self.registration_date ||= Date.today
  end
end
