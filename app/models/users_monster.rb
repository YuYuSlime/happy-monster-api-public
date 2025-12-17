class UsersMonster < ApplicationRecord
  belongs_to :user
  belongs_to :monster
  has_many :users_monsters_activity_genres
  has_many :growths
end
