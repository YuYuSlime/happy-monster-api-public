FactoryBot.define do
  factory :user do
    sequence(:name)  { |n| "user_#{n}" }
    sequence(:email) { |n| "user_#{n}@example.com" }
    password { SecureRandom.hex(8) }
  end
end
