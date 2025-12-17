class Api::V1::EmailVerificationsController < ApplicationController
  skip_before_action :verify_authenticity_token
    def create
        email = params[:email]
        code = params[:verification_code]

        if email.blank? || code.blank?
        return render json: { error: "invalid" }, status: :unprocessable_entity
        end

        evc_record = EmailVerificationCode.find_by(email: email)
        return render json: { error: "invalid" }, status: :unprocessable_entity if evc_record.nil?

        return render json: { error: "invalid" }, status: :unprocessable_entity if evc_record.expires_at <= Time.current
        return render json: { error: "invalid" }, status: :unprocessable_entity if evc_record.used_at.present?

        ok = (BCrypt::Password.new(evc_record.code_digest) == code)
        return render json: { error: "invalid" }, status: :unprocessable_entity unless ok

        token = SecureRandom.urlsafe_base64(32)
        session_expires_at = 30.minutes.from_now

        ActiveRecord::Base.transaction do
        # 同時実行を防ぐために、セッションの作成と返答が完了するまで認証コードのレコードが他の処理で参照できなくする
        evc_record.lock!
        raise StandardError, "transaction_failed" if evc_record.used_at.present?

        evc_record.update!(used_at: Time.current)

        OneTimePasswordVerifiedSession.create!(
            email: email,
            token_digest: Digest::SHA256.hexdigest(token),
            expires_at: session_expires_at
        )
        end

        cookies[:otp_verified_sessions] = {
        value: token,
        expires: session_expires_at,
        httponly: true
        }

        render json: { next_url: "/sign_up" }, status: :ok

    rescue StandardError => e
    Rails.logger.error("[email-verification] failed: #{e.class}: #{e.message}")
    render json: { error: "internal_error" }, status: :internal_server_error
    end
end
