class EmailVerificationMailer < ApplicationMailer
  def verification_code
    @code = params.fetch(:code)
    mail(to: params.fetch(:email), subject: "メール確認コード")
  end
end
