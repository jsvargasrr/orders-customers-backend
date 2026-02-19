namespace :rswag do
  namespace :specs do
    desc 'Generate Swagger JSON files from integration tests'
    task swaggerize: :environment do
      require 'rswag/specs/swagger_formatter'
      Rswag::Specs::SwaggerFormatter.new.run
    end
  end
end
