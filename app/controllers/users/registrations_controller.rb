class Users::RegistrationsController < Devise::RegistrationsController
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

  # GET /resource/sign_up
  #  def new
  #    resource = build_resource({})
  #    respond_with resource
  #  end

  # POST /resource
  def create
    title = params[:title].presence || t('signup.default_company')

    build_resource(user_params)

    # 회원 정보부터 검증: 실패하면 회사/지점/관리자를 만들지 않고 폼을 다시 보여준다
    # 지점(branch)은 아래에서 만들어 연결하므로 여기서는 검증 대상에서 뺀다
    resource.valid?
    resource.errors.delete(:branch)
    valid = resource.errors.empty?
    valid = verify_recaptcha(model: resource) && valid if Rails.env.production?

    unless valid
      clean_up_passwords resource
      return respond_with resource
    end

    ActiveRecord::Base.transaction do
      @company = Company.create!(title: title)
      @branch = Branch.create!(company_id: @company.id, title: t('signup.default_branch'), branch_setting_attributes: { use_unique_number: true, branch_setting_user_type_attributes: { user_type_id: 1 }, branch_setting_payments_attributes: [{ payment_id: 1 }, { payment_id: 2 }] })

      resource.branch_id = @branch.id
      resource.save!

      @admin = Admin.create!(branch_id: @branch.id, name: t('signup.default_admin_name', company: title), role_admin_attributes: { role_id: 1 })
      UserAdmin.create!(user_id: resource.id, admin_id: @admin.id)

      @branch.branch_setting.user_id = resource.id
      @branch.branch_setting.save!
    end

    @user = resource
    session[:branch_id] = @branch.id
    session[:admin_id] = @admin.id

    if resource.active_for_authentication?
      set_flash_message :notice, :signed_up if is_navigational_format?
      sign_in(resource_name, resource)
      respond_with resource, location: after_sign_up_path_for(resource)
    else
      set_flash_message :notice, :"signed_up_but_#{resource.inactive_message}" if is_navigational_format?
      expire_data_after_sign_in!
      respond_with resource, location: after_inactive_sign_up_path_for(resource)
    end
  end

  def after_sign_up_path_for(resource)
    after_sign_in_path_for(resource)
  end

  # The path used after sign up for inactive accounts. You need to overwrite
  # this method in your own RegistrationsController.
  def after_inactive_sign_up_path_for(resource)
    respond_to?(:root_path) ? root_path : "/"
  end

  # The default url to be used after updating a resource. You need to overwrite
  # this method in your own RegistrationsController.
  def after_update_path_for(resource)
    signed_in_root_path(resource)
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
    params.require(:user).permit( :name, :email, :password, :password_confirmation, :salt, :encrypted_password, user_picture_attributes: [:picture])
  end
end
