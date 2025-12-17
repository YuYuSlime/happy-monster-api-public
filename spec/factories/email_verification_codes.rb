# spec/factories/email_verification_codes.rb
FactoryBot.define do
  factory :email_verification_code do
    sequence(:email) { |n| "evc_#{n}@example.com" }

    code_digest { BCrypt::Password.create("000000") }

    expires_at { 10.minutes.from_now }

    used_at { nil }
    sent_at { nil }

    trait :used do
      used_at { 1.day.ago }
    end

    trait :expired do
      expires_at { 1.day.ago }
    end

    trait :sent do
      sent_at { 1.day.ago }
    end
  end
end
