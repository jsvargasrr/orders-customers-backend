class OrderQueryService
  def initialize(params)
    @params = params
  end

  def call
    orders = base_query
    orders = apply_filters(orders)
    orders = apply_sorting(orders)
    
    paginated_orders = orders.paginated(
      page: page,
      per_page: per_page
    )

    {
      orders: serialize_orders(paginated_orders),
      pagination: pagination_metadata(orders, paginated_orders)
    }
  end

  private

  attr_reader :params

  def base_query
    Order.all
  end

  def apply_filters(orders)
    orders = orders.by_customer(params[:customer_id]) if params[:customer_id].present?
    orders = orders.by_status(params[:status]) if params[:status].present?
    
    if params[:product_name].present?
      orders = orders.where("product_name ILIKE ?", "%#{params[:product_name]}%")
    end

    orders
  end

  def apply_sorting(orders)
    sort_field = params[:sort] || 'order_date'
    sort_direction = params[:direction] || 'desc'
    
    if Order.column_names.include?(sort_field)
      orders.order("#{sort_field} #{sort_direction}")
    else
      orders.recent_first
    end
  end

  def serialize_orders(orders)
    orders.map { |order| OrderSerializer.new(order).as_json }
  end

  def pagination_metadata(all_orders, paginated_orders)
    total_count = all_orders.count
    total_pages = (total_count.to_f / per_page).ceil

    {
      current_page: page,
      per_page: per_page,
      total_pages: total_pages,
      total_count: total_count,
      has_next_page: page < total_pages,
      has_prev_page: page > 1
    }
  end

  def page
    @page ||= [params[:page].to_i, 1].max
  end

  def per_page
    @per_page ||= [[params[:per_page].to_i, 100].min, 1].max
  end
end
