class ActivityGenre < ApplicationRecord
    has_many :users_monsters_activity_genres
    has_many :growths
end
