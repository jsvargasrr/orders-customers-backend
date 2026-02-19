require 'swagger_helper'

RSpec.describe 'Customers API', type: :request do
  path '/api/v1/customers/{id}' do
    get 'Get customer' do
      tags 'Customers'
      description 'Returns customer information by customer_id'
      produces 'application/json'
      parameter name: :id, in: :path, type: :string, required: true, description: 'Customer ID'

      response '200', 'Customer found' do
        schema type: :object,
          properties: {
            id: { type: :string },
            customer_id: { type: :string },
            customer_name: { type: :string },
            email: { type: :string },
            phone: { type: :string },
            address: { type: :string },
            orders_count: { type: :integer },
            created_at: { type: :string, format: :date_time }
          }

        let(:customer) { create(:customer) }
        let(:id) { customer.customer_id }
        run_test!
      end

      response '404', 'Customer not found' do
        let(:id) { 'non-existent-id' }
        run_test!
      end
    end
  end
end
