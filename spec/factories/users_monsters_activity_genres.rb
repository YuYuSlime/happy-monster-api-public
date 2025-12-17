FactoryBot.define do
  factory :users_monsters_activity_genre do
    association :users_monster
    association :activity_genre
    experience { 0 }
  end
end
