require 'rails_helper'

RSpec.describe Api::V1::AuthController, type: :controller do
  describe 'POST #login' do
    context 'with valid API key' do
      it 'returns JWT token' do
        post :login, params: { api_key: 'valid-key' }
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['token']).to be_present
        expect(json['token_type']).to eq('Bearer')
        expect(json['expires_in']).to be_present
      end
    end

    context 'with invalid API key' do
      it 'returns unauthorized' do
        post :login, params: { api_key: '' }
        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json['error']).to eq('Invalid API key')
      end
    end
  end
end
