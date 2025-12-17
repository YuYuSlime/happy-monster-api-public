class Api::V1::UsersMonstersController < ApplicationController
    skip_before_action :verify_authenticity_token
    before_action :authenticate_user!
    def show
    user = current_user

    users_monster = UsersMonster.includes(:monster).find_by(user_id: user.id, alive: true)
    unless users_monster
      return render json: { error: "alive monster not found" }, status: :not_found
    end

    activity_records = UsersMonstersActivityGenre
                         .where(users_monster_id: users_monster.id)
                         .includes(:activity_genre)

    activities_obj = activity_records.map do |record|
      {
        activity_genre_id: record.activity_genre_id,
        activity_name:     record.activity_genre&.activity,
        experience:        record.experience
      }
    end

    render json: {
      nickname:           users_monster.nickname,
      current_experience: users_monster.current_experience,
      evolvable:          users_monster.evolvable,
      activities:         activities_obj,
      specie_data: {
        image_url: users_monster.monster.image_url,
        max_experience: users_monster.monster.max_experience
      }
    }
    end
    def create
      user = current_user
      base_monster = Monster.find_by(id: 1).name
      requested_name = params[:name]
      unless requested_name
        render json: { error: "name parameter is missing" }, status: :bad_request
        return
      end
      if UsersMonster.exists?(user_id: user.id, alive: true)
        render json: { error: "alive monster must be unique" }, status: :bad_request
        return
      end
      nickname       = requested_name.presence || base_monster.name
      users_monster = UsersMonster.create!(user_id: user.id, monster_id: 1, current_experience: 0, alive: true, nickname: nickname)
        (1..6).each do |genre_id|
          UsersMonstersActivityGenre.create!(
          users_monster_id:  users_monster.id,
          activity_genre_id: genre_id,
          experience:        0)
        end
    end
end
