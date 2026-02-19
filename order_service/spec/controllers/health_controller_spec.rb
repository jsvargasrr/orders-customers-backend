require 'rails_helper'

RSpec.describe HealthController, type: :controller do
  describe 'GET #check' do
    context 'when all services are healthy' do
      before do
        allow(ActiveRecord::Base.connection).to receive(:execute).and_return(true)
        allow(Redis.current).to receive(:ping).and_return('PONG')
      end

      it 'returns healthy status' do
        get :check
        expect(response).to have_http_status(:ok)
        json = JSON.parse(response.body)
        expect(json['status']).to eq('healthy')
      end

      it 'includes all health checks' do
        get :check
        json = JSON.parse(response.body)
        expect(json['checks']).to include('database', 'rabbitmq', 'redis')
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
        json = JSON.parse(response.body)
        expect(json['status']).to eq('unhealthy')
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
        json = JSON.parse(response.body)
        expect(json['status']).to eq('ready')
      end
    end

    context 'when database is not ready' do
      before do
        allow(ActiveRecord::Base.connection).to receive(:execute)
          .and_raise(StandardError.new('DB Error'))
      end

      it 'returns not ready status' do
        get :ready
        expect(response).to have_http_status(:service_unavailable)
      end
    end
  end
end
