require 'rails_helper'

RSpec.describe Api::V1::OrdersController, type: :controller do
  let(:customer_id) { 'test-customer-123' }
  let(:customer_data) do
    {
      'customer_id' => customer_id,
      'customer_name' => 'Test Customer'
    }
  end

  before do
    allow_any_instance_of(CustomerServiceClient).to receive(:get_customer)
      .and_return(customer_data)
    allow_any_instance_of(EventPublisher).to receive(:publish_order_created)
  end

  describe 'GET #index' do
    let!(:order1) { create(:order, customer_id: customer_id) }
    let!(:order2) { create(:order, customer_id: customer_id) }

    it 'returns success' do
      get :index
      expect(response).to have_http_status(:success)
    end

    it 'returns orders' do
      get :index
      json = JSON.parse(response.body)
      expect(json['orders']).to be_an(Array)
    end

    context 'with customer_id filter' do
      let!(:other_order) { create(:order, customer_id: 'other-customer') }

      it 'filters by customer_id' do
        get :index, params: { customer_id: customer_id }
        json = JSON.parse(response.body)
        expect(json['orders'].count).to eq(2)
      end
    end

    context 'with pagination' do
      before { create_list(:order, 25, customer_id: customer_id) }

      it 'paginates results' do
        get :index, params: { page: 1, per_page: 20 }
        json = JSON.parse(response.body)
        expect(json['orders'].count).to eq(20)
        expect(json['pagination']['per_page']).to eq(20)
      end
    end
  end

  describe 'POST #create' do
    let(:valid_params) do
      {
        order: {
          customer_id: customer_id,
          product_name: 'Test Product',
          quantity: 2,
          price: 99.99,
          status: 'pending'
        }
      }
    end

    context 'with valid params' do
      it 'creates an order' do
        expect {
          post :create, params: valid_params
        }.to change(Order, :count).by(1)
      end

      it 'returns created status' do
        post :create, params: valid_params
        expect(response).to have_http_status(:created)
      end

      it 'returns order data' do
        post :create, params: valid_params
        json = JSON.parse(response.body)
        expect(json['customer_id']).to eq(customer_id)
        expect(json['product_name']).to eq('Test Product')
      end
    end

    context 'with invalid params' do
      let(:invalid_params) { valid_params.deep_merge(order: { quantity: -1 }) }

      it 'does not create an order' do
        expect {
          post :create, params: invalid_params
        }.not_to change(Order, :count)
      end

      it 'returns unprocessable_entity status' do
        post :create, params: invalid_params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    context 'with non-existent customer' do
      before do
        allow_any_instance_of(CustomerServiceClient).to receive(:get_customer)
          .and_return(nil)
      end

      it 'does not create an order' do
        expect {
          post :create, params: valid_params
        }.not_to change(Order, :count)
      end

      it 'returns error message' do
        post :create, params: valid_params
        json = JSON.parse(response.body)
        expect(json['error']).to be_present
      end
    end
  end

  describe 'GET #show' do
    let(:order) { create(:order) }

    it 'returns order' do
      get :show, params: { id: order.id }
      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json['id']).to eq(order.id)
    end

    context 'when order does not exist' do
      it 'returns not_found' do
        get :show, params: { id: 'non-existent-id' }
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
