class Api::V1::EmailRegistrationsController < ApplicationController
  skip_before_action :verify_authenticity_token
  OTP_LENGTH = 6
  OTP_TTL = 10.minutes
  def create
    # 空文字、emailパラメータがないときの判定
    if params[:email].blank?
      return render json: { error: "email is required" }, status: :bad_request
    end

    email = params[:email].to_s.strip.downcase

    # emailの形式が正しいかの判定
    unless valid_email_format?(email)
      return render json: { error: "invalid_email" }, status: :unprocessable_entity
    end

    # emailがすでに使われていないかの判定
    if User.exists?(email: email)
      return render json: { error: "email is already taken" }, status: :unprocessable_entity
    end

    # ワンタイムパスワードの作成
    code = format("%0#{OTP_LENGTH}d", SecureRandom.random_number(10**OTP_LENGTH))
    expires_at = Time.current + OTP_TTL


    emailVerification = EmailVerificationCode.find_or_initialize_by(email: email)

    emailVerification.assign_attributes(
        code_digest: BCrypt::Password.create(code),
        expires_at: expires_at,
        used_at: nil,
        sent_at: nil
    )

    emailVerification.save!

    EmailVerificationMailer.with(email: email, code: code).verification_code.deliver_now
    emailVerification.update!(sent_at: Time.current)


    head :no_content
    rescue StandardError => e
    Rails.logger.error("[email-registration] failed: #{e.class}: #{e.message}")
    render json: { error: "internal_error" }, status: :internal_server_error
    end
  private
    def valid_email_format?(email)
    email.match?(/\A[^@\s]+@[^@\s]+\z/)
  end
end
