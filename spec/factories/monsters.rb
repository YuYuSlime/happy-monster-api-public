FactoryBot.define do
  factory :monster do
    sequence(:name)       { |n| "monster_#{n}" }
    sequence(:description) { |n| "Monster description #{n}" }
    sequence(:image_url)  { |n| "https://example.com/monsters/#{n}.png" }

    max_experience { 0 }
  end
end
