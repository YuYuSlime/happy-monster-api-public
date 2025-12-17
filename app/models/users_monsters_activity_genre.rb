class UsersMonstersActivityGenre < ApplicationRecord
  belongs_to :users_monster
  belongs_to :activity_genre
end
