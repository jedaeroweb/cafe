class Users::RegistrationsController < ApplicationController
  before_action :redirect_if_authenticated, only: [:new, :create]
  before_action :require_authentication, only: [:edit, :update, :destroy]
  before_action :protect_demo_user, only: [:edit, :update, :destroy]

  def index
    @users = User.order('id desc').page(params[:page]).per(10)

    respond_to do |format|
      format.html # index.html.erb
      format.json { render :json => @notices }
    end
  end

  def show
    @users = User.order('id desc').page(params[:page]).per(10)

    respond_to do |format|
      format.html # index.html.erb
      format.json { render :json => @notices }
    end
  end

  def new
    @user = User.new
  end

  def create
    title = params[:title].presence || t('signup.default_company')

    @user = User.new(user_params)

    # 회원 정보부터 검증: 실패하면 회사/지점/관리자를 만들지 않고 폼을 다시 보여준다
    # 지점(branch)은 아래에서 만들어 연결하므로 여기서는 검증 대상에서 뺀다
    @user.valid?
    @user.errors.delete(:branch)
    valid = @user.errors.empty?
    valid = verify_recaptcha(model: @user) && valid if Rails.env.production?

    unless valid
      return render :new, status: :unprocessable_content
    end

    ActiveRecord::Base.transaction do
      @company = Company.create!(title: title)
      @branch = Branch.create!(company_id: @company.id, title: t('signup.default_branch'), branch_setting_attributes: { use_unique_number: true, branch_setting_user_type_attributes: { user_type_id: 1 }, branch_setting_payments_attributes: [{ payment_id: 1 }, { payment_id: 2 }] })

      @user.branch_id = @branch.id
      @user.save!

      @admin = Admin.create!(branch_id: @branch.id, name: t('signup.default_admin_name', company: title), role_admin_attributes: { role_id: 1 })
      UserAdmin.create!(user_id: @user.id, admin_id: @admin.id)

      @branch.branch_setting.user_id = @user.id
      @branch.branch_setting.save!
    end

    start_new_session_for(@user)
    session[:branch_id] = @branch.id
    session[:admin_id] = @admin.id
    redirect_to after_authentication_path, notice: t('auth.signed_up')
  end

  def edit
    @user = current_user
  end

  def update
    @user = current_user
    attributes = account_params
    current_password = attributes.delete(:current_password).to_s
    # 비밀번호를 비워 두면 바꾸지 않는다
    attributes = attributes.except(:password, :password_confirmation) if attributes[:password].blank?

    unless @user.authenticate_password(current_password)
      @user.assign_attributes(attributes)
      @user.errors.add(:current_password, :invalid)
      return render :edit, status: :unprocessable_content
    end

    if @user.update(attributes)
      # 비밀번호를 바꾸면 다른 기기는 로그아웃한다
      @user.sessions.where.not(id: Current.session.id).destroy_all if attributes.key?(:password)
      redirect_to root_path, notice: t('auth.account_updated')
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    current_user.destroy!
    terminate_session
    redirect_to root_path, notice: t('auth.account_destroyed'), status: :see_other
  end

  #def layout
  #  if params[:no_layout].present?
  #    return false
  #  else
  #    return 'user'
  #  end
  #end

  protected

  # 여러 사람이 함께 쓰는 체험 계정은 수정하거나 탈퇴할 수 없다
  def protect_demo_user
    redirect_to root_path, alert: t('demo.protected') if current_user&.demo?
  end

  def user_params
    params.require(:user).permit( :name, :email, :password, :password_confirmation, user_picture_attributes: [:picture])
  end

  def account_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :current_password, user_picture_attributes: [:picture])
  end
end
