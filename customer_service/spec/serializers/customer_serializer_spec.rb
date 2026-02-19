require 'rails_helper'

RSpec.describe CustomerSerializer, type: :serializer do
  let(:customer) { create(:customer) }
  let(:serializer) { described_class.new(customer) }

  describe '#as_json' do
    it 'serializes customer correctly' do
      result = serializer.as_json

      expect(result[:id]).to eq(customer.id)
      expect(result[:customer_id]).to eq(customer.customer_id)
      expect(result[:customer_name]).to eq(customer.customer_name)
      expect(result[:email]).to eq(customer.email)
      expect(result[:address]).to eq(customer.address)
      expect(result[:orders_count]).to eq(customer.orders_count)
    end

    it 'includes timestamps in ISO8601 format' do
      result = serializer.as_json
      expect(result[:created_at]).to match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/)
    end
  end
end
