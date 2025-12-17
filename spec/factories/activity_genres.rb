FactoryBot.define do
  factory :activity_genre do
    sequence(:activity) { |n| "activity_#{n}" }

    trait :meal do
      activity { "meal" }
    end

    trait :sleep do
      activity { "sleep" }
    end

    trait :study do
      activity { "study" }
    end

    trait :sport do
      activity { "sport" }
    end

    trait :hobby do
      activity { "hobby" }
    end

    trait :chill do
      activity { "chill" }
    end
  end
end
