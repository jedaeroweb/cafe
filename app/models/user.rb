class User < ApplicationRecord
  after_initialize :default_values

  include OmniauthAttributesConcern
  include SinglePicture
  has_secure_password
  include LegacyPassword

  PASSWORD_MIN_LENGTH = 6

  # 정보 수정 화면에서 본인 확인에 쓰는 현재 비밀번호 (저장하지 않는다)
  attr_accessor :current_password

  normalizes :email, with: ->(email) { email.strip.downcase }
  # 전화번호에는 유니크 인덱스가 있으므로 빈 값은 nil 로 저장한다
  normalizes :phone, with: ->(phone) { phone.strip.presence }

  validates_length_of :name, within: 1..60
  validates :email, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates_uniqueness_of :email
  validates_length_of :email, within: 4..150, allow_blank: true
  validates_uniqueness_of :phone, allow_blank: true
  validates_length_of :password, minimum: PASSWORD_MIN_LENGTH, allow_nil: true

  belongs_to :branch
  has_one :user_admin, dependent: :destroy
  has_one :role, through: :user_admin
  has_one :user_picture, -> { order id: :desc }, dependent: :destroy
  has_one :user_group, dependent: :destroy
  has_one :user_unique_number, dependent: :destroy
  has_one :group, through: :user_group
  has_one :user_point, dependent: :destroy
  has_many :orders, dependent: :nullify
  has_many :user_authentications, dependent: :destroy
  has_many :sessions, dependent: :destroy

  accepts_picture :user_picture
  accepts_nested_attributes_for :user_admin, allow_destroy: true, update_only: true
  accepts_nested_attributes_for :user_authentications, allow_destroy: true
  accepts_nested_attributes_for :user_group, allow_destroy: true, update_only: true

  # 그룹을 비워서 보내면 그룹에서 뺀다
  def user_group_attributes=(attributes)
    super(attributes.merge(_destroy: attributes[:group_id].blank?))
  end

  def self.create_from_omniauth(params)
    self.__send__(params.provider, params)
  end

  # 체험용 계정. 누구나 로그인할 수 있으므로 관리자 계정은 절대 돌려주지 않는다.
  def self.demo
    # DEMO=true 이면 로그인 폼에 공개하는 회원을 기본으로 쓴다
    email = Rails.configuration.x.demo_user_email || DemoHelper.demo_account(:user, :login)
    return if email.blank?

    user = find_by(email: email)
    user if user && !user.admin?
  end

  def admin?
    user_admin.present?
  end

  def role?(name)
    role&.role == name.to_s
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
