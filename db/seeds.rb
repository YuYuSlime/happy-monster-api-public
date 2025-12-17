# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
bob = User.create_with(
         name: "Bob",
         password: "password",
         password_confirmation: "password"
      ).find_or_create_by!(email: "bob@railsassist.com")

carol = User.create_with(
           name: "Carol",
           password: "password",
           password_confirmation: "password"
        ).find_or_create_by!(email: "carol@railsassist.com")

ted = User.create_with(
         name: "Ted",
         password: "password",
         password_confirmation: "password"
      ).find_or_create_by!(email: "ted@railsassist.com")

alice = User.create_with(
           name: "Alice",
           password: "password",
           password_confirmation: "password"
        ).find_or_create_by!(email: "alice@railsassist.com")


if Rails.env.development?
  ActiveRecord::Base.connection.execute("TRUNCATE TABLE monsters RESTART IDENTITY CASCADE")
end

monsters = [
  {
    name: "カゲ",
    description: "a",
    image_url: "base.png",
    max_experience: 100
  },
  {
    name: "ヒナ",
    description: "a",
    image_url: "food1.png",
    max_experience: 200
  },
  {
    name: "sleep1",
    description: "a",
    image_url: "sleep1.png",
    max_experience: 200
  },
  {
    name: "シカク",
    description: "a",
    image_url: "stydy1.png",
    max_experience: 200
  },
  {
    name: "sport1",
    description: "a",
    image_url: "sport1.png",
    max_experience: 200
  },
  {
    name: "オバケ",
    description: "a",
    image_url: "hobby1.png",
    max_experience: 200
  },
  {
    name: "chill1",
    description: "a",
    image_url: "chill1.png",
    max_experience: 200
  }
]

monsters.each do |fields|
  Monster.find_or_create_by!(name: fields[:name]) do |monster|
    monster.description     = fields[:description]
    monster.image_url       = fields[:image_url]
    monster.max_experience  = fields[:max_experience]
  end
end



monsters.each do |fields|
   Monster.find_or_create_by!(name: fields[:name]) do |monster|
      monster.description = fields[:description]
      monster.image_url = fields[:image_url]
   end
end

activity_genres =  [
      { activity: "食事" },
      { activity: "睡眠" },
      { activity: "勉強" },
      { activity: "運動" },
      { activity: "趣味" },
      { activity: "休息" }
   ]

activity_genres.each do |fields|
   ActivityGenre.find_or_create_by!(activity: fields[:activity])
end

users_monsters_seeds =[
   {
    user_id: 1,
    monster_id: 1,
    nickname: "スラお",
    current_experience: 0,
    alive: true
   },
     {
    user_id: 2,
    monster_id: 2,
    nickname: "スラバ",
    current_experience: 10,
    alive: true
  }
]

users_monsters_seeds.each do |fields|
   user_id = User.find_by!(id: fields[:user_id])

      nickname = fields[:nickname]

   UsersMonster.find_or_create_by!(nickname: nickname) do |um|
      um.user_id = fields[:user_id]
      um.monster_id = fields[:monster_id]
      um.current_experience = fields[:current_experience]
      um.alive = fields[:alive]
   end
end

users_monsters_activity_seed = [
  {
    users_monster_id: 1,
    activity_genre_id: 1,
    experience: 0
  },
  {
    users_monster_id: 1,
    activity_genre_id: 2,
    experience: 0
  },
  {
    users_monster_id: 1,
    activity_genre_id: 3,
    experience: 0
  },
  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 0
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 0
  },
  {
    users_monster_id: 1,
    activity_genre_id: 6,
    experience: 0
  },
  {
    users_monster_id: 2,
    activity_genre_id: 1,
    experience: 2
  },
  {
    users_monster_id: 2,
    activity_genre_id: 2,
    experience: 4
  },
  {
    users_monster_id: 2,
    activity_genre_id: 3,
    experience: 0
  },
  {
    users_monster_id: 2,
    activity_genre_id: 4,
    experience: 0
  },
  {
    users_monster_id: 2,
    activity_genre_id: 5,
    experience: 0
  },
  {
    users_monster_id: 2,
    activity_genre_id: 6,
    experience: 5
  }
]


users_monsters_activity_seed.each do |fields|
   UsersMonstersActivityGenre.find_or_create_by!(users_monster_id: fields[:users_monster_id], activity_genre_id: fields[:activity_genre_id], experience: fields[:experience])
end

growths_seed = [
  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 5,
    chat_id: 20
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 5,
    chat_id: 40
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 2,
    chat_id: 40
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 5,
    chat_id: 41
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 2,
    chat_id: 41
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 5,
    chat_id: 42
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 2,
    chat_id: 42
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 5,
    chat_id: 43
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 2,
    chat_id: 43
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 5,
    chat_id: 44
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 2,
    chat_id: 44
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 5,
    chat_id: 45
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 2,
    chat_id: 45
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 5,
    chat_id: 46
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 2,
    chat_id: 46
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 5,
    chat_id: 47
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 2,
    chat_id: 47
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 3,
    chat_id: 48
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 3,
    chat_id: 48
  },

  {
    users_monster_id: 1,
    activity_genre_id: 4,
    experience: 3,
    chat_id: 49
  },
  {
    users_monster_id: 1,
    activity_genre_id: 5,
    experience: 3,
    chat_id: 49
  }
]


# growths_seed.each do | fields|
#    Growth.find_or_create_by!(users_monster_id: fields[:users_monster_id], activity_genre_id: fields[:activity_genre_id], experience: fields[:experience], chat_id: fields[:chat_id])
# end
(1..6).each do |genre_id|
  EvolvePath.create!(
    evolve_from_id:    1,              # 進化元モンスターID
    evolve_to_id:      genre_id + 1,   # 2〜7
    activity_genre_id: genre_id        # 1〜6
  )
end
