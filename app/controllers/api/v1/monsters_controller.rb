class Api::V1::MonstersController < ApplicationController
    skip_before_action :verify_authenticity_token
    before_action :authenticate_user!
    def show
        monster = Monster.find(params[:id])

        render json: {
          id:          monster.id,
          name:        monster.name,
          description: monster.description,
          image_url:   monster.image_url

        }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Monster not found" }, status: :not_found
      end
end
