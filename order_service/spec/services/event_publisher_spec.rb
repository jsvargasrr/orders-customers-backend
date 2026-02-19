require 'rails_helper'

RSpec.describe EventPublisher, type: :service do
  let(:order) { create(:order) }
  let(:publisher) { described_class.new }

  describe '#publish_order_created' do
    context 'when RabbitMQ is available' do
      let(:channel) { double('channel', topic: exchange, confirm_select: true) }
      let(:exchange) { double('exchange', publish: true) }
      let(:connection) { double('connection', start: true, create_channel: channel, open?: true) }

      before do
        allow(Bunny).to receive(:new).and_return(connection)
        allow(connection).to receive(:close)
        allow(channel).to receive(:close)
      end

      it 'publishes event successfully' do
        expect(exchange).to receive(:publish).with(
          anything,
          hash_including(routing_key: 'order.created', persistent: true)
        )
        result = publisher.publish_order_created(order)
        expect(result).to be true
      end

      it 'includes order data in event' do
        expect(exchange).to receive(:publish) do |payload, _options|
          event_data = JSON.parse(payload)
          expect(event_data['event_type']).to eq('order.created')
          expect(event_data['order_id']).to eq(order.id)
          expect(event_data['customer_id']).to eq(order.customer_id)
        end
        publisher.publish_order_created(order)
      end
    end

    context 'when RabbitMQ connection fails' do
      before do
        allow(Bunny).to receive(:new).and_raise(StandardError.new('Connection failed'))
      end

      it 'returns false gracefully' do
        result = publisher.publish_order_created(order)
        expect(result).to be false
      end
    end
  end

  describe '#publish_order_updated' do
    let(:channel) { double('channel', topic: exchange, confirm_select: true) }
    let(:exchange) { double('exchange', publish: true) }
    let(:connection) { double('connection', start: true, create_channel: channel, open?: true) }

    before do
      allow(Bunny).to receive(:new).and_return(connection)
      allow(connection).to receive(:close)
      allow(channel).to receive(:close)
    end

    it 'publishes update event' do
      expect(exchange).to receive(:publish).with(
        anything,
        hash_including(routing_key: 'order.updated')
      )
      publisher.publish_order_updated(order)
    end
  end
end
