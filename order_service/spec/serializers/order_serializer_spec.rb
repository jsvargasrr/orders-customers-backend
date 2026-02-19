require 'rails_helper'

RSpec.describe OrderSerializer, type: :serializer do
  let(:order) { create(:order, quantity: 2, price: 10.50) }
  let(:serializer) { described_class.new(order) }

  describe '#as_json' do
    it 'serializes order correctly' do
      result = serializer.as_json

      expect(result[:id]).to eq(order.id)
      expect(result[:customer_id]).to eq(order.customer_id)
      expect(result[:product_name]).to eq(order.product_name)
      expect(result[:quantity]).to eq(order.quantity)
      expect(result[:price]).to eq(order.price.to_s)
      expect(result[:status]).to eq(order.status)
    end

    it 'includes total_amount' do
      result = serializer.as_json
      expect(result[:total_amount]).to eq(order.total_amount.to_s)
    end

    it 'includes timestamps in ISO8601 format' do
      result = serializer.as_json
      expect(result[:order_date]).to match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/)
      expect(result[:created_at]).to match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/)
    end

    context 'when include_customer option is true' do
      let(:customer_data) do
        {
          'customer_name' => 'Test Customer',
          'address' => '123 Test St',
          'orders_count' => 5
        }
      end

      before do
        allow_any_instance_of(CustomerServiceClient).to receive(:get_customer)
          .and_return(customer_data)
      end

      it 'includes customer data' do
        result = serializer.as_json(include_customer: true)
        expect(result[:customer]).to be_present
        expect(result[:customer][:name]).to eq('Test Customer')
      end
    end
  end
end
