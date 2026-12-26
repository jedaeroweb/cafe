class Admin::OrdersController < Admin::AdminController
  before_action :set_order, only: [:show, :edit, :update, :destroy]

  # GET /orders
  # GET /orders.json
  def index
    params[:per_page] = 10 unless params[:per_page].present?

    orders = filtered_orders
    @order_count = orders.count
    @orders = orders.page(params[:page]).per(params[:per_page]).order(id: :desc)
    @payments = branch_payments
    # 숨긴 상품도 지난 주문을 찾을 수 있게 넣는다
    @search_products = Product.where(branch_id: session[:branch_id]).includes(:translations, product_category: :translations).ordered
  end

  # GET /orders/1
  # GET /orders/1.json
  def show
  end

  # GET /orders/new
  def new
    params[:per_page] = 10 unless params[:per_page].present?

    @order = Order.new
    @order.order_products.build

    condition = { branch_id: session[:branch_id], enable: true }

    if @current_branch_setting.use_product_category
      @product_categories = ProductCategory.where(condition).ordered

      if params[:product_category_id]
        @product_category = @product_categories.find(params[:product_category_id])
      else
        unless @product_categories.empty?
          @product_category = @product_categories.first
        end
      end
    end

    @user_counts = 0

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
      @users = User.includes(:user_unique_number).where(condition).where(condition_sql, '%' + params[:search_word].strip + '%').page(params[:page]).per(params[:per_page]).order('id desc')
    else
      @user_count = User.includes(:user_unique_number).where(condition).count
      @users = User.includes(:user_unique_number).where(condition).page(params[:page]).per(params[:per_page]).order('id desc')
    end

    if @user_counts == 1
      @user = @users[0]
    end

    if @current_branch_setting.use_product_category
      if @product_category.present?
        condition[:product_category_id] = @product_category.id
      else
        condition[:product_category_id] = nil
      end
    end

    @products = Product.where(condition).ordered.page(params[:page]).per(params[:per_page])

    @payment_count = Payment.joins(:branch_setting_payments).where({ :branch_setting_payments => { branch_setting_id: @current_branch_setting, enable: true }, enable: true }).count
    @payments = Payment.joins(:branch_setting_payments).where({ :branch_setting_payments => { branch_setting_id: @current_branch_setting, enable: true }, enable: true })
  end

  # GET /orders/1/edit
  def edit
  end

  # POST /orders
  # POST /orders.json
  def create
    result = false

    begin

      @order = Order.new(order_params)
      @order.save!

      ca = calculate_account(@order.order_products, params[:payment_method])
      OrderPayment.create!(:order_id => @order.id, :payment_id => params[:payment_method])
      @order.update(price: ca[:total_price], payment: ca[:total_price])
      result = true

      respond_to do |format|
        if result
          format.html { redirect_to new_admin_order_path, notice: 'Order was successfully created.' }
          format.json { render :show, status: :created, location: @order }
        else
          format.html { render :new }
          format.json { render json: @order.errors, status: :unprocessable_content }
        end
      end

    rescue ActiveRecord::RecordInvalid => exception
      flash[:alert] = exception.message
      redirect_to new_admin_order_path
    end
  end

  # PATCH/PUT /orders/1
  # PATCH/PUT /orders/1.json
  def update
    if @order.update(order_params)
      redirect_to admin_order_path(@order), notice: t(:message_saved)
    else
      render :edit, status: :unprocessable_content
    end
  end

  # DELETE /orders/1
  # DELETE /orders/1.json
  def destroy
    @order.destroy
    respond_to do |format|
      format.html { redirect_to admin_orders_url, notice: 'Order was successfully destroyed.' }
      format.json { head :no_content }
    end
  end

  private

  # 주문 목록의 검색 조건 (views/admin/orders/_search_form)
  def filtered_orders
    orders = Order.where(branch_id: session[:branch_id], enable: true)
    orders = orders.where(transaction_date: search_date(:start_date)..) if search_date(:start_date)
    orders = orders.where(transaction_date: ..search_date(:end_date)) if search_date(:end_date)
    orders = orders.where(payment: search_amount(:min_payment)..) if search_amount(:min_payment)
    orders = orders.where(payment: ..search_amount(:max_payment)) if search_amount(:max_payment)
    orders = orders.where(id: OrderPayment.where(payment_id: params[:payment_id]).select(:order_id)) if params[:payment_id].present?
    orders = orders.where(id: OrderProduct.where(product_id: params[:product_id]).select(:order_id)) if params[:product_id].present?

    orders
  end

  def search_date(name)
    params[name].presence&.to_date
  rescue Date::Error
    nil
  end

  def search_amount(name)
    Integer(params[name].to_s.delete(','), 10, exception: false)
  end

  # 지점에서 쓰는 결제방법과, 지금은 안 쓰지만 지난 주문에 남아 있는 결제방법
  def branch_payments
    setting = BranchSetting.where(branch_id: session[:branch_id])
    used = OrderPayment.where(order_id: Order.where(branch_id: session[:branch_id]).select(:id))
    Payment.where(id: BranchSettingPayment.where(branch_setting_id: setting.select(:id)).select(:payment_id))
           .or(Payment.where(id: used.select(:payment_id))).order(:id)
  end

  def calculate_account(s, payment_method)
    a = { total_price: 0 }
    if s.empty?
      return a
    end

    s.each do |ss|
      pp = ss.product.price * ss.quantity

      a[:total_price] += pp
    end

    return a
  end

  # Use callbacks to share common setup or constraints between actions.
  def set_order
    @order = Order.where(branch_id: session[:branch_id]).find(params[:id])
  end

  # Only allow a list of trusted parameters through.
  def order_params
    params.require(:order).permit(:user_id, :transaction_date, :price, :discount, :payment, order_products_attributes: [:id, :product_id, :price, :quantity]).merge(branch_id: session[:branch_id])
  end
end
