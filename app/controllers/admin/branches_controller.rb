class Admin::BranchesController < Admin::AdminController
  before_action :set_branch, only: [:show, :edit, :update, :destroy]

  # GET /branches
  # GET /branches.json
  def index
    params[:per_page] = 10 unless params[:per_page].present?

    condition = { company_id: current_admin.branch.company_id }

    @branch_count = Branch.where(condition).count
    @branches = Branch.where(condition).includes(:translations, :branch_picture, branch_setting: [{ user_type: :translations }, { payments: :translations }]).page(params[:page]).per(params[:per_page]).order('id desc')
  end

  # GET /branches/1
  # GET /branches/1.json
  def show
  end

  # GET /branches/new
  def new
    @branch = Branch.new
  end

  # GET /branches/1/edit
  def edit
  end

  # POST /branches
  def create
    @branch = Branch.new(branch_params)
    @branch.company_id = @current_branch.company_id

    if @branch.save
      redirect_to admin_branch_path(@branch), notice: t(:message_saved)
    else
      render :new, status: :unprocessable_content
    end
  end

  # PATCH/PUT /branches/1
  def update
    if @branch.update(branch_params)
      redirect_to admin_branch_path(@branch), notice: t(:message_saved)
    else
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /branches/1
  # DELETE /branches/1.json
  def destroy
    # 로그인한 관리자가 속한 지점을 지우면 자기 계정까지 사라진다
    return redirect_to(admin_branches_url, alert: t(:cannot_delete_own_branch), status: :see_other) if @branch.id == current_user.branch_id

    if @branch.destroy
      session[:branch_id] = current_user.branch_id if session[:branch_id].to_i == @branch.id
      redirect_to admin_branches_url, notice: t(:message_deleted), status: :see_other
    else
      redirect_to admin_branches_url, alert: @branch.errors.full_messages.to_sentence, status: :see_other
    end
  end

  def switch
    session[:branch_id] = switchable_branches.find(params[:id]).id

    set_branch_setting

    respond_to do |format|
      format.html { redirect_to admin_branches_url, notice: t(:branch_switched) }
      format.json { head :no_content }
    end
  end

  private

  # 다른 회사의 지점은 열거나 전환하지 못한다
  def company_branches
    Branch.where(company_id: current_admin.branch.company_id)
  end

  def set_branch
    @branch = company_branches.find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def branch_params
    permitted = params.require(:branch).permit(:title, :enable,
                                               branch_setting_attributes: [:use_unique_number, :use_product_category, :use_group, branch_setting_user_type_attributes: [:user_type_id], payment_ids: []],
                                               branch_picture_attributes: [:picture, :_destroy])

    # 포인트를 쓰지 않는 회원형태에서는 포인트결제를 뺀다
    setting = permitted[:branch_setting_attributes]
    if setting && setting.dig(:branch_setting_user_type_attributes, :user_type_id).to_i == UserType::WITHOUT_POINTS
      setting[:payment_ids]&.delete(Payment::POINT.to_s)
    end

    permitted
  end
end
