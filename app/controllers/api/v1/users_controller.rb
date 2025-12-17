class Api::V1::UsersController < ApplicationController
    skip_before_action :verify_authenticity_token
    def create
        token = cookies[:otp_verified_sessions].to_s
        return render json: { error: "bad_request" }, status: :bad_request if token.empty?

        token_digest = Digest::SHA256.hexdigest(token)
        otp_session = OneTimePasswordVerifiedSession.find_by(token_digest: token_digest)

        if otp_session.nil? || otp_session.expires_at <= Time.current || otp_session.used_at.present?
            return render json: { error: "invalid_verification" }, status: :unprocessable_entity
        end

        name = params[:name].to_s.strip
        password = params[:password].to_s

        if name.empty? || password.empty?
            return render json: { error: "bad_request" }, status: :bad_request
        end

        user = User.new(email: otp_session.email, name: name, password: password)

        ActiveRecord::Base.transaction do
            user = User.create!(email: otp_session.email, name: name, password: password)
            otp_session.update!(used_at: Time.current)
        end
            cookies.delete(:otp_verified_sessions)
            session[:user_id] = user.id
            render status: :ok, json: {
                next_url: "chats"
            }
        rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
            render status: :unprocessable_entity, json: { error: "invalid_request" }
    end
end
