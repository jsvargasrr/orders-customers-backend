require 'rails_helper'

RSpec.describe Order, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:customer_id) }
    it { is_expected.to validate_presence_of(:product_name) }
    it { is_expected.to validate_presence_of(:quantity) }
    it { is_expected.to validate_presence_of(:price) }
    it { is_expected.to validate_presence_of(:status) }

    it { is_expected.to validate_numericality_of(:quantity).is_greater_than(0).only_integer }
    it { is_expected.to validate_numericality_of(:price).is_greater_than_or_equal_to(0) }

    it { is_expected.to validate_inclusion_of(:status).in_array(%w[pending confirmed shipped delivered cancelled]) }
  end

  describe 'scopes' do
    let!(:order1) { create(:order, customer_id: 'customer-1', status: 'pending') }
    let!(:order2) { create(:order, customer_id: 'customer-1', status: 'confirmed') }
    let!(:order3) { create(:order, customer_id: 'customer-2', status: 'pending') }

    describe '.by_customer' do
      it 'returns orders for specific customer' do
        expect(Order.by_customer('customer-1').count).to eq(2)
      end
    end

    describe '.by_status' do
      it 'returns orders with specific status' do
        expect(Order.by_status('pending').count).to eq(2)
      end
    end

    describe '.recent_first' do
      it 'orders by order_date desc' do
        orders = Order.recent_first
        expect(orders.first.order_date).to be >= orders.last.order_date
      end
    end
  end

  describe '#total_amount' do
    let(:order) { build(:order, quantity: 3, price: 10.50) }

    it 'calculates total correctly' do
      expect(order.total_amount).to eq(31.50)
    end
  end

  describe '#can_be_cancelled?' do
    it 'returns true for pending orders' do
      order = build(:order, status: 'pending')
      expect(order.can_be_cancelled?).to be true
    end

    it 'returns true for confirmed orders' do
      order = build(:order, status: 'confirmed')
      expect(order.can_be_cancelled?).to be true
    end

    it 'returns false for shipped orders' do
      order = build(:order, status: 'shipped')
      expect(order.can_be_cancelled?).to be false
    end
  end
end
