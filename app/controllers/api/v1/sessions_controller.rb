class Api::V1::SessionsController < ApplicationController
    skip_before_action :verify_authenticity_token
    def new
    end
    def create
        begin
            creds = params.require(:user).permit(:email, :password)
        end
        email = creds[:email].to_s.downcase
        password = creds[:password]
        user = User.find_by(email: email)
                if user && user.authenticate(password)
                    session[:user_id] = user.id
            render json: { next_url: "chats" }, status: :ok
                else
            render json: { code: "invalid_credentials", message: "Sign in failed" }, status: :bad_request
                end
    end
    def destroy
    end
end
