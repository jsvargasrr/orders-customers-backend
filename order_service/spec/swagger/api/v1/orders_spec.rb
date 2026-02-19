require 'swagger_helper'

RSpec.describe 'Orders API', type: :request do
  path '/api/v1/orders' do
    get 'List orders' do
      tags 'Orders'
      description 'Returns a paginated list of orders'
      produces 'application/json'
      parameter name: :customer_id, in: :query, type: :string, required: false, description: 'Filter by customer ID'
      parameter name: :page, in: :query, type: :integer, required: false, description: 'Page number'
      parameter name: :per_page, in: :query, type: :integer, required: false, description: 'Items per page'

      response '200', 'Orders retrieved successfully' do
        schema type: :object,
          properties: {
            orders: {
              type: :array,
              items: {
                type: :object,
                properties: {
                  id: { type: :string },
                  customer_id: { type: :string },
                  product_name: { type: :string },
                  quantity: { type: :integer },
                  price: { type: :string },
                  status: { type: :string },
                  order_date: { type: :string, format: :date_time }
                }
              }
            },
            pagination: {
              type: :object,
              properties: {
                current_page: { type: :integer },
                per_page: { type: :integer },
                total_pages: { type: :integer },
                total_count: { type: :integer }
              }
            }
          }

        let(:customer_id) { 'test-customer' }
        run_test!
      end
    end

    post 'Create order' do
      tags 'Orders'
      description 'Creates a new order'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :order, in: :body, schema: {
        type: :object,
        properties: {
          order: {
            type: :object,
            properties: {
              customer_id: { type: :string },
              product_name: { type: :string },
              quantity: { type: :integer },
              price: { type: :number },
              status: { type: :string, enum: ['pending', 'confirmed', 'shipped', 'delivered', 'cancelled'] }
            },
            required: ['customer_id', 'product_name', 'quantity', 'price']
          }
        }
      }

      response '201', 'Order created successfully' do
        schema type: :object,
          properties: {
            id: { type: :string },
            customer_id: { type: :string },
            product_name: { type: :string },
            quantity: { type: :integer },
            price: { type: :string },
            status: { type: :string },
            order_date: { type: :string, format: :date_time }
          }

        let(:order) do
          {
            order: {
              customer_id: 'test-customer-123',
              product_name: 'Test Product',
              quantity: 2,
              price: 99.99,
              status: 'pending'
            }
          }
        end

        before do
          allow_any_instance_of(CustomerServiceClient).to receive(:get_customer)
            .and_return({ 'customer_id' => 'test-customer-123' })
          allow_any_instance_of(EventPublisher).to receive(:publish_order_created)
        end

        run_test!
      end

      response '422', 'Validation error' do
        let(:order) { { order: { customer_id: '', product_name: '' } } }
        run_test!
      end
    end
  end

  path '/api/v1/orders/{id}' do
    get 'Show order' do
      tags 'Orders'
      description 'Returns a specific order'
      produces 'application/json'
      parameter name: :id, in: :path, type: :string, required: true

      response '200', 'Order found' do
        schema type: :object,
          properties: {
            id: { type: :string },
            customer_id: { type: :string },
            product_name: { type: :string },
            quantity: { type: :integer },
            price: { type: :string },
            status: { type: :string }
          }

        let(:id) { create(:order).id }
        run_test!
      end

      response '404', 'Order not found' do
        let(:id) { 'non-existent-id' }
        run_test!
      end
    end
  end
end
