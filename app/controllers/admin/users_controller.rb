class Admin::UsersController < Admin::AdminController
  include AdminListEditing

  before_action :set_user, only: [:show, :edit, :update, :destroy]
  helper_method :login_editable?, :role_editable?, :assignable_roles, :member_path, :members_path, :edit_member_path, :admin_screen?

  # GET /Users
  # GET /Users.json
  def index
    params[:per_page] = 10 unless params[:per_page].present?

    # 사용을 끈 회원도 다시 켤 수 있게 목록에 보여준다
    condition = { branch_id: session[:branch_id] }

    like = false

    if params[:search_field].present? and params[:search_word].present?
      case params[:search_field]
      when 'name'
        condition_sql = 'name like ?'
        like = true
      when 'phone'
        condition_sql = 'phone like ?'
        like = true
      when 'unique_number'
        condition_sql = 'user_unique_numbers.unique_number like ?'
        like = true
      end
    end

    if like
      @user_count = User.includes(:user_unique_number).where(condition).where(condition_sql, '%' + params[:search_word].strip + '%').count
      @users = User.select('users.*').includes(:user_unique_number).where(condition).where(condition_sql, '%' + params[:search_word].strip + '%').page(params[:page]).per(params[:per_page]).order('id desc')
    else
      @user_count = User.includes(:user_unique_number).where(condition).count
      @users = User.select('users.*').includes(:user_unique_number).where(condition).page(params[:page]).per(params[:per_page]).order('id desc')
    end
  end

  # GET /Users/1
  # GET /Users/1.json
  def show
    @orders = @user.orders.order(id: :desc).limit(5)
  end

  # GET /Users/new
  def new
    @user = User.new
  end

  # GET /Users/1/edit
  def edit
  end

  # POST /Users
  # POST /Users.json
  def create
    @user = User.new(user_params)

    respond_to do |format|
      if @user.save
        format.html { redirect_to member_path(@user), notice: t(:message_saved) }
        format.json { render :show, status: :created, location: @user }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /Users/1
  # PATCH/PUT /Users/1.json
  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to member_path(@user), notice: t(:message_saved) }
        format.json { render :show, status: :ok, location: @user }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /Users/1
  # DELETE /Users/1.json
  def destroy
    return redirect_to(admin_users_url, alert: t(:cannot_delete_self), status: :see_other) if @user == current_user

    raise CanCan::AccessDenied if @user.admin? && !can_manage_admin?(@user)

    if @user.destroy
      redirect_to admin_users_url, notice: t(:message_deleted), status: :see_other
    else
      redirect_to admin_users_url, alert: @user.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  # 관리자 화면(AdminsController)이 같은 화면을 쓰면서 주소만 바꾼다
  def admin_screen? = false
  def member_path(user) = admin_user_path(user)
  def members_path = admin_users_path
  def edit_member_path(user) = edit_admin_user_path(user)

  def set_user
    @user = User.where(branch_id: session[:branch_id]).find(params[:id])
  end

  # 관리자와 연결된 회원의 로그인 정보는 관리자를 고칠 수 있는 사람만, 공개된 체험 계정은 아무도 바꾸지 못한다
  def login_editable?(user)
    return true if user.nil? || user.new_record?

    !user.demo? && (!user.admin? || can_manage_admin?(user))
  end

  # 관리자 권한을 주거나 바꿀 수 있는지. 본인 권한은 바꾸지 못하고, 비밀번호가 공개된 체험 계정은 관리자가 될 수 없다
  def role_editable?(user)
    return false unless can?(:update, UserAdmin)
    return true if user.nil? || user.new_record?

    user != current_admin && !user.demo? && (!user.admin? || can_manage_admin?(user))
  end

  # 본인보다 높은 권한은 줄 수 없다
  def assignable_roles
    Role.where(enable: true, role: Role::RANKS.drop(current_admin.role.rank)).order(:id)
  end

  # 권한을 비우면 일반 회원이 된다
  def role_attributes(user)
    role_id = params.dig(:user, :user_admin_attributes, :role_id)
    return if role_id.nil? || !role_editable?(user)
    return { _destroy: true } if role_id.blank?
    raise CanCan::AccessDenied unless assignable_roles.exists?(id: role_id)

    { role_id: role_id }
  end

  # Only allow a list of trusted parameters through.
  def user_params
    target = User.find_by(id: params[:id])
    permitted = [:name, :phone, :birthday, :enable, { user_picture_attributes: [:picture, :_destroy] }]
    # load_and_authorize_resource 가 @user 와 지점 설정을 정하기 전에도 불린다. 저장할 때는 둘 다 정해져 있다
    permitted += [:email, :password] if login_editable?(target)
    permitted << { user_group_attributes: [:group_id] } if @current_branch_setting&.use_group

    attributes = params.require(:user).permit(permitted)
    # 수정할 때 비밀번호를 비워 두면 바꾸지 않는다
    attributes.delete(:password) if params[:id] && attributes[:password].blank?
    role = role_attributes(target)
    attributes = attributes.merge(user_admin_attributes: role) if role
    # 수정할 때는 지점을 바꾸지 않는다 (다른 지점으로 전환한 채 본인 정보를 고칠 수 있다)
    params[:id] ? attributes : attributes.merge(branch_id: session[:branch_id])
  end
end
