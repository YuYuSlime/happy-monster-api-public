FactoryBot.define do
  factory :chat do
    association :user
    sequence(:content) { |n| "chat_#{n}" }
  end
end
