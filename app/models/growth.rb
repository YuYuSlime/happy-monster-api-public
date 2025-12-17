class Growth < ApplicationRecord
  belongs_to :users_monster
  belongs_to :activity_genre
  belongs_to :chat
  has_one :user, through: :users_monster
end
