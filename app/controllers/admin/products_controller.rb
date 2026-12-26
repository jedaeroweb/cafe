class Admin::ProductsController < Admin::AdminController
  include AdminListEditing

  before_action :set_product, only: [:show, :edit, :update, :destroy]

  # GET /Products
  # GET /Products.json
  def index
    params[:per_page] = 10 unless params[:per_page].present?

    condition = { branch_id: session[:branch_id] }

    if @current_branch_setting.use_product_category
      @product_categories = ProductCategory.where(condition).ordered

      if params[:product_category_id]
        @product_category = @product_categories.find(params[:product_category_id])
      else
        unless @product_categories.empty?
          @product_category = @product_categories.first
        end
      end

      if @product_category.present?
        condition[:product_category_id] = @product_category.id
      end
    end

    @product_count = Product.where(condition).count
    @products = Product.where(condition).page(params[:page]).per(params[:per_page]).ordered
  end

  # GET /Products/1
  # GET /Products/1.json
  def show
  end

  # GET /Products/new
  def new
    @product = Product.new(product_category_id: params[:product_category_id])
  end

  # GET /Products/1/edit
  def edit
  end

  # POST /Products
  # POST /Products.json
  def create
    @product = Product.new(product_params)

    respond_to do |format|
      if @product.save
        format.html { redirect_to admin_products_path, notice: t(:message_saved) }
        format.json { render :show, status: :created, location: @product }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @product.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /Products/1
  # PATCH/PUT /Products/1.json
  def update
    respond_to do |format|
      if @product.update(product_params)
        format.html { redirect_to admin_product_path(@product), notice: t(:message_saved) }
        format.json { render :show, status: :ok, location: @product }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @product.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /Products/1
  # DELETE /Products/1.json
  def destroy
    if @product.destroy
      redirect_to admin_products_url, notice: t(:message_deleted), status: :see_other
    else
      redirect_to admin_products_url, alert: @product.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private

  # 목록이 분류별로 나오므로 순서도 분류 안에서 매긴다
  def sortable_records(ids)
    products = super
    return products unless @current_branch_setting.use_product_category

    category_ids = products.where(id: ids).distinct.pluck(:product_category_id)
    products.where(product_category_id: category_ids) if category_ids.one? || category_ids == [nil]
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_product
    # 저장할 때 현재 지점의 상품이 되므로 다른 지점 상품은 열지 못하게 한다
    @product = Product.where(branch_id: session[:branch_id]).find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def product_params
    params.require(:product).permit(:product_category_id, :title, :price, :content, :enable, product_pictures_attributes: [:id, :picture, :_destroy]).merge(branch_id: session[:branch_id])
  end
end
