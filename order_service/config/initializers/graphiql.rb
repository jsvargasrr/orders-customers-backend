if Rails.env.development?
  GraphiQL::Rails.config.headers['Authorization'] = ->(context) { "Bearer #{context[:token]}" }
end
