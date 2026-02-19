require 'rails_helper'

RSpec.describe OrderQueryService, type: :service do
  let!(:customer1) { create(:order, customer_id: 'customer-1', product_name: 'Product A') }
  let!(:customer2) { create(:order, customer_id: 'customer-2', product_name: 'Product B') }
  let!(:order1) { create(:order, customer_id: 'customer-1', order_date: 2.days.ago) }
  let!(:order2) { create(:order, customer_id: 'customer-1', order_date: 1.day.ago) }

  describe '#call' do
    context 'without filters' do
      it 'returns all orders' do
        service = described_class.new({})
        result = service.call

        expect(result[:orders].count).to eq(4)
        expect(result[:pagination][:total_count]).to eq(4)
      end
    end

    context 'with customer_id filter' do
      it 'returns only orders for that customer' do
        service = described_class.new(customer_id: 'customer-1')
        result = service.call

        expect(result[:orders].count).to eq(3)
        result[:orders].each do |order|
          expect(order[:customer_id]).to eq('customer-1')
        end
      end
    end

    context 'with pagination' do
      it 'returns paginated results' do
        service = described_class.new(page: 1, per_page: 2)
        result = service.call

        expect(result[:orders].count).to eq(2)
        expect(result[:pagination][:per_page]).to eq(2)
        expect(result[:pagination][:current_page]).to eq(1)
      end
    end

    context 'with sorting' do
      it 'sorts by order_date desc by default' do
        service = described_class.new({})
        result = service.call

        dates = result[:orders].map { |o| o[:order_date] }
        expect(dates).to eq(dates.sort.reverse)
      end
    end

    context 'with product_name search' do
      it 'filters by product name' do
        service = described_class.new(product_name: 'Product A')
        result = service.call

        expect(result[:orders].count).to eq(1)
        expect(result[:orders].first[:product_name]).to eq('Product A')
      end
    end
  end
end
