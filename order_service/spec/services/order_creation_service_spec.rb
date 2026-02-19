require 'rails_helper'

RSpec.describe OrderCreationService, type: :service do
  let(:customer_id) { 'existing-customer-123' }
  let(:order_params) do
    {
      customer_id: customer_id,
      product_name: 'Test Product',
      quantity: 2,
      price: 99.99,
      status: 'pending'
    }
  end
  let(:customer_data) do
    {
      'customer_id' => customer_id,
      'customer_name' => 'Test Customer',
      'email' => 'test@example.com'
    }
  end

  describe '#call' do
    context 'with valid params and existing customer' do
      before do
        allow_any_instance_of(CustomerServiceClient).to receive(:get_customer)
          .and_return(customer_data)
        allow_any_instance_of(EventPublisher).to receive(:publish_order_created)
      end

      it 'creates an order' do
        service = described_class.new(order_params)
        result = service.call

        expect(result.success?).to be true
        expect(result.order).to be_persisted
        expect(result.order.customer_id).to eq(customer_id)
      end

      it 'publishes an event' do
        event_publisher = instance_double(EventPublisher)
        allow(EventPublisher).to receive(:new).and_return(event_publisher)
        expect(event_publisher).to receive(:publish_order_created)

        service = described_class.new(order_params)
        service.call
      end
    end

    context 'with non-existent customer' do
      before do
        allow_any_instance_of(CustomerServiceClient).to receive(:get_customer)
          .and_return(nil)
      end

      it 'does not create an order' do
        service = described_class.new(order_params)
        result = service.call

        expect(result.success?).to be false
        expect(result.order).to be_nil
        expect(result.errors).to include(/Customer.*not found/)
      end
    end

    context 'with invalid order params' do
      let(:invalid_params) { order_params.merge(quantity: -1) }

      before do
        allow_any_instance_of(CustomerServiceClient).to receive(:get_customer)
          .and_return(customer_data)
      end

      it 'returns errors' do
        service = described_class.new(invalid_params)
        result = service.call

        expect(result.success?).to be false
        expect(result.errors).not_to be_empty
      end
    end

    context 'when customer service is unavailable' do
      before do
        allow_any_instance_of(CustomerServiceClient).to receive(:get_customer)
          .and_raise(StandardError.new('Service unavailable'))
      end

      it 'does not create an order' do
        service = described_class.new(order_params)
        result = service.call

        expect(result.success?).to be false
        expect(result.errors).not_to be_empty
      end
    end
  end
end
