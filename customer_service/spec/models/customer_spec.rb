require 'rails_helper'

RSpec.describe Customer, type: :model do
  describe 'validations' do
    it { is_expected.to validate_presence_of(:customer_id) }
    it { is_expected.to validate_presence_of(:customer_name) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_presence_of(:address) }
    it { is_expected.to validate_presence_of(:orders_count) }

    it { is_expected.to validate_uniqueness_of(:customer_id) }
    it { is_expected.to validate_uniqueness_of(:email) }

    it { is_expected.to validate_numericality_of(:orders_count).is_greater_than_or_equal_to(0).only_integer }
  end

  describe '#increment_orders_count!' do
    let(:customer) { create(:customer, orders_count: 5) }

    it 'increments orders_count' do
      expect {
        customer.increment_orders_count!
      }.to change(customer, :orders_count).by(1)
    end
  end

  describe '#decrement_orders_count!' do
    let(:customer) { create(:customer, orders_count: 5) }

    it 'decrements orders_count' do
      expect {
        customer.decrement_orders_count!
      }.to change(customer, :orders_count).by(-1)
    end

    context 'when orders_count is 0' do
      let(:customer) { create(:customer, orders_count: 0) }

      it 'does not decrement below 0' do
        customer.decrement_orders_count!
        expect(customer.orders_count).to eq(0)
      end
    end
  end
end
