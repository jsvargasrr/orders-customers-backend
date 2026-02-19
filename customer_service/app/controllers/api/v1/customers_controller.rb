module Api
  module V1
    class CustomersController < ApplicationController
      # GET /api/v1/customers/:id
      def show
        customer = Customer.find_by!(customer_id: params[:id])
        render_success(CustomerSerializer.new(customer).as_json)
      end
    end
  end
end
