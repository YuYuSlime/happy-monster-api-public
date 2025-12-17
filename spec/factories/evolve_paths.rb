FactoryBot.define do
  factory :evolve_path do
    association :evolve_from, factory: :monster
    association :evolve_to,   factory: :monster
    association :activity_genre
  end
end
