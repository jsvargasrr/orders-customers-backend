require 'rails_helper'

RSpec.describe CustomerServiceClient, type: :service do
  let(:client) { described_class.new }
  let(:customer_id) { 'test-customer-123' }
  let(:customer_data) do
    {
      'id' => 'uuid-123',
      'customer_id' => customer_id,
      'customer_name' => 'Test Customer',
      'email' => 'test@example.com',
      'address' => '123 Test St',
      'orders_count' => 5
    }
  end

  describe '#get_customer' do
    context 'when customer exists' do
      before do
        stub_request(:get, "http://localhost:3001/api/v1/customers/#{customer_id}")
          .to_return(
            status: 200,
            body: customer_data.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'returns customer data' do
        result = client.get_customer(customer_id)
        expect(result).to eq(customer_data)
      end

      it 'caches the result' do
        expect(CustomerCacheService).to receive(:new).and_call_original
        client.get_customer(customer_id)
        client.get_customer(customer_id)
      end
    end

    context 'when customer does not exist' do
      before do
        stub_request(:get, "http://localhost:3001/api/v1/customers/#{customer_id}")
          .to_return(status: 404)
      end

      it 'returns nil' do
        result = client.get_customer(customer_id)
        expect(result).to be_nil
      end
    end

    context 'when service is unavailable' do
      before do
        stub_request(:get, "http://localhost:3001/api/v1/customers/#{customer_id}")
          .to_timeout
      end

      it 'returns nil' do
        result = client.get_customer(customer_id)
        expect(result).to be_nil
      end
    end

    context 'when circuit breaker is open' do
      before do
        allow_any_instance_of(CircuitBreaker).to receive(:call_allowed?).and_return(false)
      end

      it 'returns nil without making request' do
        expect(WebMock).not_to have_requested(:get, /customers/)
        result = client.get_customer(customer_id)
        expect(result).to be_nil
      end
    end
  end

  describe '#health_check' do
    context 'when service is healthy' do
      before do
        stub_request(:get, 'http://localhost:3001/health')
          .to_return(status: 200)
      end

      it 'returns true' do
        expect(client.health_check).to be true
      end
    end

    context 'when service is unhealthy' do
      before do
        stub_request(:get, 'http://localhost:3001/health')
          .to_return(status: 500)
      end

      it 'returns false' do
        expect(client.health_check).to be false
      end
    end
  end
end
