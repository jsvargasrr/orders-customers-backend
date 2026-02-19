require 'faker'

# Clear existing data
Customer.destroy_all

puts "Creating customers..."

50.times do |i|
  Customer.create!(
    customer_id: SecureRandom.uuid,
    customer_name: Faker::Name.name,
    email: Faker::Internet.unique.email,
    phone: Faker::PhoneNumber.phone_number,
    address: Faker::Address.full_address,
    orders_count: Faker::Number.between(from: 0, to: 100)
  )
end

puts "Created #{Customer.count} customers"
