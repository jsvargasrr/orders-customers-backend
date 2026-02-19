require 'rails_helper'

RSpec.describe CustomerCacheService, type: :service do
  let(:service) { described_class.new }
  let(:customer_id) { 'test-customer-123' }
  let(:customer_data) do
    {
      'customer_id' => customer_id,
      'customer_name' => 'Test Customer',
      'email' => 'test@example.com'
    }
  end

  describe '#get' do
    context 'when customer is cached' do
      before do
        allow(Redis).to receive(:new).and_return(double(get: customer_data.to_json))
      end

      it 'returns cached customer data' do
        result = service.get(customer_id)
        expect(result).to eq(customer_data)
      end
    end

    context 'when customer is not cached' do
      before do
        allow(Redis).to receive(:new).and_return(double(get: nil))
      end

      it 'returns nil' do
        result = service.get(customer_id)
        expect(result).to be_nil
      end
    end

    context 'when Redis connection fails' do
      before do
        allow(Redis).to receive(:new).and_raise(StandardError.new('Connection failed'))
      end

      it 'returns nil gracefully' do
        result = service.get(customer_id)
        expect(result).to be_nil
      end
    end
  end

  describe '#set' do
    context 'when Redis is available' do
      let(:redis_mock) { double(setex: true) }

      before do
        allow(Redis).to receive(:new).and_return(redis_mock)
      end

      it 'caches customer data' do
        expect(redis_mock).to receive(:setex).with(
          "customer:#{customer_id}",
          300,
          customer_data.to_json
        )
        service.set(customer_id, customer_data)
      end

      it 'returns true on success' do
        result = service.set(customer_id, customer_data)
        expect(result).to be true
      end
    end

    context 'when Redis connection fails' do
      before do
        allow(Redis).to receive(:new).and_raise(StandardError.new('Connection failed'))
      end

      it 'returns false gracefully' do
        result = service.set(customer_id, customer_data)
        expect(result).to be false
      end
    end
  end

  describe '#delete' do
    context 'when Redis is available' do
      let(:redis_mock) { double(del: 1) }

      before do
        allow(Redis).to receive(:new).and_return(redis_mock)
      end

      it 'deletes cached customer data' do
        expect(redis_mock).to receive(:del).with("customer:#{customer_id}")
        service.delete(customer_id)
      end

      it 'returns true on success' do
        result = service.delete(customer_id)
        expect(result).to be true
      end
    end
  end
end
