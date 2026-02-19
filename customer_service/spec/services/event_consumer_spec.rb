require 'rails_helper'

RSpec.describe EventConsumer, type: :service do
  let(:consumer) { described_class.new }
  let(:event_data) do
    {
      'event_type' => 'order.created',
      'customer_id' => 'test-customer-123',
      'order_id' => 'order-123'
    }
  end

  describe '#handle_order_created' do
    context 'when customer exists' do
      let!(:customer) { create(:customer, customer_id: 'test-customer-123', orders_count: 5) }

      it 'increments orders_count' do
        expect {
          consumer.send(:handle_order_created, event_data, 'event-id-123')
        }.to change { customer.reload.orders_count }.by(1)
      end
    end

    context 'when customer does not exist' do
      it 'does not raise error' do
        expect {
          consumer.send(:handle_order_created, event_data, 'event-id-123')
        }.not_to raise_error
      end
    end
  end
end
