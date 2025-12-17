class User < ApplicationRecord
    has_secure_password
    validates :email, presence: true
    validates :name, presence: true, length: { maximum: 12 }
    has_many :chats, dependent: :destroy
    has_many :users_monsters, dependent: :destroy
    has_many :users_monsters_activity_genres, through: :users_monsters, dependent: :destroy
    has_many :growths, through: :users_monsters, dependent: :destroy
end
