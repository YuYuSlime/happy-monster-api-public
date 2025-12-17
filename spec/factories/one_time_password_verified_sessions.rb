FactoryBot.define do
  factory :one_time_password_verified_session do
    sequence(:email) { |n| "user_#{n}@example.com" }
    token_digest { Digest::SHA256.hexdigest("test-raw-token") }
    expires_at { 30.minutes.from_now }
    used_at { nil }
  end
end
