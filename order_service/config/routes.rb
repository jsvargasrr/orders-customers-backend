Rails.application.routes.draw do
  # GraphQL endpoint (Bonus)
  post "/graphql", to: "graphql#execute"
  
  # GraphQL UI (development only)
  if Rails.env.development?
    mount GraphiQL::Rails::Engine, at: "/graphiql", graphql_path: "/graphql"
  end

  # API versioning
  namespace :api do
    namespace :v1 do
      # Authentication
      post '/auth/login', to: 'auth#login'

      # Metrics (public)
      get '/metrics', to: 'metrics#index'

      # Feature Flags (public)
      get '/feature_flags', to: 'feature_flags#index'

      # Orders (protected)
      resources :orders, only: [:index, :create, :show] do
        collection do
          get :health
        end
      end
    end
  end

  # Health check (public)
  get '/health', to: 'health#check'
  get '/ready', to: 'health#ready'
end
