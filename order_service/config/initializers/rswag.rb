Rswag::Ui.configure do |c|
  # List the Swagger endpoints that you want to be documented through the
  # swagger-ui. The first parameter is the path (absolute or relative to the UI
  # host) to the corresponding endpoint and the second is a title that will be
  # displayed within the swagger-ui. Both are optional.
  #
  # NOTE: If you're using rswag-specs to generate Swagger files, you'll need to
  # ensure that they are accessible to the swagger-ui. If you're using Rails,
  # you can do this by adding the following to your config/routes.rb:
  #
  #   mount Rswag::Api::Engine => '/api-docs'
  #   mount Rswag::Ui::Engine => '/api-docs'
  #
  # and then visit http://localhost:3000/api-docs

  c.swagger_endpoint '/api-docs/v1/swagger.yaml', 'Order Service API V1'

  # Add Basic Auth in case your API is private
  # c.basic_auth_enabled = true
  # c.basic_auth_credentials 'username', 'password'
end
