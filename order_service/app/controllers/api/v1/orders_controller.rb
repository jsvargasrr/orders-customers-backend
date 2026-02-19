module Api
  module V1
    class OrdersController < ApplicationController
      include Authenticable
      before_action :set_order, only: [:show]

      # GET /api/v1/orders
      def index
        result = OrderQueryService.new(params).call
        render_success(result)
      end

      # GET /api/v1/orders/:id
      def show
        render_success(OrderSerializer.new(@order).as_json)
      end

      # POST /api/v1/orders
      def create
        result = OrderCreationService.new(order_params).call

        if result.success?
          render_success(
            OrderSerializer.new(result.order).as_json,
            status: :created
          )
        else
          render_error(result.errors.join(', '), status: :unprocessable_entity)
        end
      end

      private

      def order_params
        params.require(:order).permit(
          :customer_id,
          :product_name,
          :quantity,
          :price,
          :status,
          :order_date
        )
      end

      def set_order
        @order = Order.find(params[:id])
      end
    end
  end
end
