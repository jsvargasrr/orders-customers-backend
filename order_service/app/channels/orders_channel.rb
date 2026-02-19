class OrdersChannel < ApplicationCable::Channel
  def subscribed
    stream_from "orders:#{params[:customer_id]}" if params[:customer_id].present?
    stream_from "orders:all" if params[:all] == 'true'
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end

  def receive(data)
    # Handle incoming messages if needed
    ActionCable.server.broadcast("orders:#{params[:customer_id]}", data)
  end
end
