FactoryBot.define do
  factory :growth do
    association :users_monster
    association :activity_genre
    association :chat
    experience { 1 }
  end
end
