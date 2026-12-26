class Admin::PointsController < Admin::AdminController
  before_action :set_point, only: [:show, :edit, :update, :destroy]

  # GET /users
  # GET /users.json
  def index
    params[:per_page] = 10 unless params[:per_page].present?

    if params[:user_id].present?
      condition = { users: { branch_id: session[:branch_id], enable: true, id: params[:user_id] } }
    else
      condition = { users: { branch_id: session[:branch_id], enable: true } }
    end

    @point_count = Point.joins(:users).where(condition).count
    @points = Point.joins(:users).where(condition).page(params[:page]).per(params[:per_page]).order('points.id desc')
  end

  # GET /users/1
  # GET /users/1.json
  def show
  end

  # GET /points/new
  def new
    @point = Point.new
    @member = branch_members.find_by(id: params[:user_id])
  end

  # GET /points/1/edit
  def edit
  end

  # POST /points
  def create
    @point = Point.new(point_params)
    @member = branch_members.find_by(id: params[:point][:user_id])
    @point.user_point = @member.user_point || @member.build_user_point if @member

    if @point.save
      redirect_to admin_point_path(@point), notice: t(:message_saved)
    else
      render :new, status: :unprocessable_content
    end
  end

  # PATCH/PUT /points/1
  def update
    if @point.update(point_params)
      redirect_to admin_point_path(@point), notice: t(:message_saved)
    else
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /users/1
  # DELETE /users/1.json
  def destroy
    @point.destroy
    respond_to do |format|
      format.html { redirect_to admin_points_url, notice: t(:message_deleted) }
      format.json { head :no_content }
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_point
    @point = Point.joins(:users).where(users: { branch_id: session[:branch_id] }).find(params[:id])
  end

  # 포인트를 줄 수 있는 회원
  def branch_members
    User.where(branch_id: session[:branch_id], enable: true)
  end
  helper_method :branch_members

  # Only allow a list of trusted parameters through.
  def point_params
    params.require(:point).permit(:point, :enable)
  end
end
