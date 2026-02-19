require 'rails_helper'

RSpec.describe Api::V1::CustomersController, type: :controller do
  describe 'GET #show' do
    let(:customer) { create(:customer) }

    context 'when customer exists' do
      it 'returns success' do
        get :show, params: { id: customer.customer_id }
        expect(response).to have_http_status(:success)
      end

      it 'returns customer data' do
        get :show, params: { id: customer.customer_id }
        json = JSON.parse(response.body)
        expect(json['customer_id']).to eq(customer.customer_id)
        expect(json['customer_name']).to eq(customer.customer_name)
      end
    end

    context 'when customer does not exist' do
      it 'returns not_found' do
        get :show, params: { id: 'non-existent-id' }
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
