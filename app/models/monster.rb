class Monster < ApplicationRecord
    has_many :users_monsters, dependent: :destroy
end
