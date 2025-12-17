FactoryBot.define do
  factory :users_monster do
    association :user
    association :monster

    alive                         { true }
    sequence(:current_experience) { |n| n }
    sequence(:nickname)           { |n| "test_nn_#{n}" }

    trait :with_random_activity_genres do
      after(:create) do |users_monster|
        genre_definitions = [
          { id: 1, trait: :meal  },
          { id: 2, trait: :sleep },
          { id: 3, trait: :study },
          { id: 4, trait: :sport },
          { id: 5, trait: :hobby },
          { id: 6, trait: :chill }
        ]
        if ActivityGenre.count.zero?
          genre_definitions.each do |config|
            genre = FactoryBot.create(
              :activity_genre,
              config[:trait],
              id: config[:id]
            )
          end
        end
        genre_definitions.each do |config|
          genre = ActivityGenre.find(config[:id])

          FactoryBot.create(
            :users_monsters_activity_genre,
            users_monster: users_monster,
            activity_genre: genre,
            experience: rand(0..10)
          )
        end
      end
    end
  end
end
