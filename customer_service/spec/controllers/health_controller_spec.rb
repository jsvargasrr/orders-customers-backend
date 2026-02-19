require 'rails_helper'

RSpec.describe HealthController, type: :controller do
  describe 'GET #check' do
    context 'when service is healthy' do
      before do
        allow(ActiveRecord::Base.connection).to receive(:execute).and_return(true)
      end

      it 'returns healthy status' do
        get :check
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['status']).to eq('healthy')
      end
    end

    context 'when database is unhealthy' do
      before do
        allow(ActiveRecord::Base.connection).to receive(:execute)
          .and_raise(StandardError.new('DB Error'))
      end

      it 'returns unhealthy status' do
        get :check
        expect(response).to have_http_status(:service_unavailable)
      end
    end
  end

  describe 'GET #ready' do
    context 'when database is ready' do
      before do
        allow(ActiveRecord::Base.connection).to receive(:execute).and_return(true)
      end

      it 'returns ready status' do
        get :ready
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
