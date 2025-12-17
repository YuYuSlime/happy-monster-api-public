require "rails_helper"

RSpec.describe "Api::V1::EmailRegistrations", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:path) { "/api/v1/email_registration" }
  let(:email) { "sample@example.com" }

  # 時刻の固定化
  # ワンタイムパスワードの作成時刻、期限切れ、メール送信日時のテストはこの値から1分以内の誤差を認める
  let(:fixed_now) { Time.zone.parse("2025-01-01 12:34:56") }

  let(:request_params) { { email: email } }

  subject(:post_email_registration) do
    post path, params: request_params, as: :json
  end

  def json
    JSON.parse(response.body)
  end

  before do
    # メール配信処理のダブル
    delivery = instance_double(ActionMailer::MessageDelivery, deliver_now: true)
    # メール作成のダブル
    mailer   = double("EmailVerificationMailerInstance", verification_code: delivery)
    allow(EmailVerificationMailer).to receive(:with).and_return(mailer)
  end

  describe "emailが送られた時" do
    context "emailの形式が正しい時" do
      context "emailがUserに使われてない時" do
        context "EmailVerificationCodeにOTPが存在する時" do
          before do
            travel_to(fixed_now)
          end

          after do
            travel_back
          end

          context "元々のOTPが使用済みでないとき（used_at=nil）" do
            let!(:evc) do
              FactoryBot.create(
                :email_verification_code,
                email: email,
                code_digest: BCrypt::Password.create("000000"),
                expires_at: 1.day.ago,
                used_at: nil,
                sent_at: 1.day.ago
              )
            end

            let!(:before_digest) { evc.code_digest }

            before do
              post_email_registration
              evc.reload
            end

            it "レコードの数が変わらないこと" do
              expect(EmailVerificationCode.where(email: email).count).to eq(1)
            end

            it "otp（code_digest）が元々セットしてたものから変わっていること" do
              expect(evc.code_digest).not_to eq(before_digest)
            end

            it "used_atがnilになっていること" do
              expect(evc.used_at).to be_nil
            end

            it "expired_atが実行時刻から10分後になっていること" do
              expect(evc.expires_at).to be_within(1.minute).of(fixed_now + 10.minutes)
            end

            it "sent_atが送信時刻になっていること" do
              expect(evc.sent_at).to be_within(1.minute).of(fixed_now)
            end

            it "204が返ること" do
              expect(response).to have_http_status(:no_content)
            end
          end

          context "元々のOTPが使用済みなとき" do
            let!(:evc) do
              FactoryBot.create(
                :email_verification_code,
                email: email,
                code_digest: BCrypt::Password.create("000000"),
                expires_at: 1.day.ago,
                used_at: 1.day.ago,
                sent_at: 1.day.ago
              )
            end

            let!(:before_digest) { evc.code_digest }

            before do
              post_email_registration
              evc.reload
            end

            it "レコードの数が変わらないこと" do
              expect(EmailVerificationCode.where(email: email).count).to eq(1)
            end

            it "otp（code_digest）が元々セットしてたものから変わっていること" do
              expect(evc.code_digest).not_to eq(before_digest)
            end

            it "used_atがnilになっていること" do
              expect(evc.used_at).to be_nil
            end

            it "expired_atが実行時刻から10分後になっていること" do
              expect(evc.expires_at).to be_within(1.minute).of(fixed_now + 10.minutes)
            end

            it "sent_atが送信時刻になっていること" do
              expect(evc.sent_at).to be_within(1.minute).of(fixed_now)
            end

            it "204が返ること" do
              expect(response).to have_http_status(:no_content)
            end
          end
        end

        context "EmailVerificationCodeにOTPが存在しない時" do
          before do
            travel_to(fixed_now)
            post_email_registration
          end

          after do
            travel_back
          end

          let!(:evc) { EmailVerificationCode.find_by(email: email) }

          it "レコードが1件作成されること" do
            expect(EmailVerificationCode.where(email: email).count).to eq(1)
          end

          it "used_atがnilになっていること" do
            expect(evc.used_at).to be_nil
          end

          it "expired_atが実行時刻から10分後になってること" do
            expect(evc.expires_at).to be_within(1.minute).of(fixed_now + 10.minutes)
          end

          it "sent_atが送信時刻になっていること" do
            expect(evc.sent_at).to be_within(1.minute).of(fixed_now)
          end

          it "204が返ること" do
            expect(response).to have_http_status(:no_content)
          end
        end

        context "DB更新でエラーが起きた時" do
          before do
            allow_any_instance_of(EmailVerificationCode)
              .to receive(:save!)
              .and_raise(StandardError.new("db error"))

            post_email_registration
          end

          it "500 internal_errorを返すこと" do
            expect(response).to have_http_status(:internal_server_error)
            expect(json).to include("error" => "internal_error")
          end
        end

        context "メール送信でエラーが起きた時" do
          before do
            delivery = instance_double(ActionMailer::MessageDelivery)
            allow(delivery).to receive(:deliver_now).and_raise(StandardError.new("smtp error"))
            mailer = double("EmailVerificationMailerInstance", verification_code: delivery)
            allow(EmailVerificationMailer).to receive(:with).and_return(mailer)

            post_email_registration
          end

          it "500 internal_errorを返すこと" do
            expect(response).to have_http_status(:internal_server_error)
            expect(json).to include("error" => "internal_error")
          end
        end
      end

      context "emailがUserに使われてる時" do
        before do
          FactoryBot.create(:user, email: email)
          post_email_registration
        end

        it "422とemail is already takenが返ること" do
          expect(response).to have_http_status(:unprocessable_entity)
          expect(json).to include("error" => "email is already taken")
        end
      end
    end

    context "emailの形式が正しくない時" do
      let(:request_params) { { email: "invalid-email-without-at" } }

      before do
        post_email_registration
      end

      it "422とinvalid_emailが返ること" do
        expect(response).to have_http_status(:unprocessable_entity)
        expect(json).to include("error" => "invalid_email")
      end
    end

    context "emailが空のとき" do
      let(:request_params) { { email: "" } }

      before do
        post_email_registration
      end

      it "400 'email is required' が返ること" do
        expect(response).to have_http_status(:bad_request)
        expect(json).to include("error" => "email is required")
      end
    end
  end

  describe "emailが送られてない時" do
    let(:request_params) { { name: "someone" } }

    before do
      post_email_registration
    end

    it "400 'email is required' が返ること" do
      expect(response).to have_http_status(:bad_request)
      expect(json).to include("error" => "email is required")
    end
  end
end
