Rails.application.routes.draw do
  # Swagger/OpenAPI documentation
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'

  namespace :api do
    namespace :v1 do
      resources :customers, only: [:show] do
        collection do
          get :health
          get :metrics
        end
      end
    end
  end

  get '/health', to: 'health#check'
  get '/ready', to: 'health#ready'
end
