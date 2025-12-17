class Api::V1::EvolvesController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :authenticate_user!

    def create
    user = current_user
    users_monster = UsersMonster.find_by(user_id: user.id, alive: true)
            unless users_monster
              return render json: { error: "Alive monster not found for current user" }, status: :not_found
            end
    if !users_monster.evolvable
      return render json: { error: "The monster does not get enough experiences" }, status: :bad_request
    end

    # 進化に使った経験値を現在の経験値から引く
    current_exp = users_monster.current_experience
    current_form_max_exp = users_monster.monster.max_experience

    next_exp = current_exp - current_form_max_exp

    # 分岐進化
    max_genre = UsersMonstersActivityGenre.where(users_monster_id: users_monster.id).order(experience: :desc).first.activity_genre
    next_form = EvolvePath.find_by(evolve_from_id: users_monster.monster_id, activity_genre_id: max_genre)

    users_monster.update!(monster_id: next_form&.evolve_to_id, evolvable: false, current_experience: next_exp)

    # 進化後の経験値を現在の経験値が上回ってた場合再度進化可能
    new_form_max_exp =  users_monster.monster.max_experience
    if next_exp >= new_form_max_exp
      users_monster.update(evolvable: true)
    end

    # フロントに新しいモンスターの情報を返してモーダルに表示させる
    monster_master = users_monster.monster
    default_name = monster_master.name
    description = monster_master.description
    image_url = monster_master.image_url

    render json: { default_name: default_name, description: description, image_url: image_url }, status: :ok
  end
end
