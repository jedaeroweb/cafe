class Admin::ProductCategoriesController < Admin::AdminController
  include AdminListEditing

  before_action :set_product_category, only: [:show, :edit, :update, :destroy]

  # GET /Products
  # GET /Products.json
  def index
    params[:per_page] = 10 unless params[:per_page].present?

    condition = { branch_id: session[:branch_id] }

    @product_category_count = ProductCategory.where(condition).count
    @product_categories = ProductCategory.where(condition).page(params[:page]).per(params[:per_page]).ordered
  end

  # GET /Products/1
  # GET /Products/1.json
  def show
    # 많으면 앞의 12개만 보여주고 나머지는 상품 목록에서 본다
    @products = @product_category.products.ordered.includes(:product_pictures).limit(12)
  end

  # GET /Products/new
  def new
    @product_category = ProductCategory.new
  end

  # GET /Products/1/edit
  def edit
  end

  # POST /Products
  # POST /Products.json
  def create
    @product_category = ProductCategory.new(product_category_params)

    respond_to do |format|
      if @product_category.save
        format.html { redirect_to admin_product_categories_path, notice: t(:message_saved) }
        format.json { render :show, status: :created, location: @product_category }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @product_category.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /Products/1
  # PATCH/PUT /Products/1.json
  def update
    respond_to do |format|
      if @product_category.update(product_category_params)
        format.html { redirect_to admin_product_category_path(@product_category), notice: t(:message_saved) }
        format.json { render :show, status: :ok, location: @product_category }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @product_category.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /Products/1
  # DELETE /Products/1.json
  def destroy
    if @product_category.destroy
      redirect_to admin_product_categories_url, notice: t(:message_deleted), status: :see_other
    else
      redirect_to admin_product_categories_url, alert: @product_category.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  # Use callbacks to share common setup or constraints between actions.
  def set_product_category
    # 저장할 때 현재 지점의 분류가 되므로 다른 지점 분류는 열지 못하게 한다
    @product_category = ProductCategory.where(branch_id: session[:branch_id]).find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def product_category_params
    params.require(:product_category).permit(:title, :enable).merge(branch_id: session[:branch_id])
  end
end
