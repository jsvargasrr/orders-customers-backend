# Load environment variables from .env file
if Rails.env.development? || Rails.env.test?
  require 'dotenv'
  Dotenv.load
end
