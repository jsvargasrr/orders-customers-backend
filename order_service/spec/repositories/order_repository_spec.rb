require 'rails_helper'

RSpec.describe OrderRepository, type: :repository do
  let(:repository) { described_class.new }
  let!(:order1) { create(:order, customer_id: 'customer-1', status: 'pending') }
  let!(:order2) { create(:order, customer_id: 'customer-1', status: 'confirmed') }
  let!(:order3) { create(:order, customer_id: 'customer-2', status: 'pending') }

  describe '#find_by_customer' do
    it 'returns orders for specific customer' do
      orders = repository.find_by_customer('customer-1')
      expect(orders.count).to eq(2)
      expect(orders.pluck(:customer_id).uniq).to eq(['customer-1'])
    end
  end

  describe '#find_by_status' do
    it 'returns orders with specific status' do
      orders = repository.find_by_status('pending')
      expect(orders.count).to eq(2)
      expect(orders.pluck(:status).uniq).to eq(['pending'])
    end
  end
end
