require 'rails_helper'

RSpec.describe "Api::V1::EmailVerifications", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:path) { "/api/v1/email_confirmation" }
  let(:fixed_now) { Time.zone.parse("2025-01-01 12:34:56") }

  let(:email) { "sample@example.com" }
  let(:raw_code) { "123456" }

  let(:request_params) { { email: email, verification_code: raw_code } }

  subject(:post_email_verification) do
    post path, params: request_params, as: :json
  end

  def json
    JSON.parse(response.body)
  end

  def expect_invalid_422!
    expect(response).to have_http_status(:unprocessable_entity)
    expect(json).to include("error" => "invalid")
  end

  describe "パラメータにemail, codeが入っている時" do
    before { travel_to(fixed_now) }
    after  { travel_back }

    context "emailのevcが存在する時" do
      context "evcが期限切れでない時" do
        context "evcが使用済みでない時" do
          before do
            FactoryBot.create(
              :email_verification_code,
              email: email,
              code_digest: BCrypt::Password.create(raw_code),
              expires_at: fixed_now + 5.minutes,
              used_at: nil
            )
          end

          # 正常系
          context "1度送信した時" do
            let!(:before_session_count) { OneTimePasswordVerifiedSession.count }

            before do
              post_email_verification
            end

            let!(:evc) { EmailVerificationCode.find_by!(email: email) }
            let!(:session_record) do
              OneTimePasswordVerifiedSession.order(created_at: :desc).find_by!(email: email)
            end

            it "evcのused_atが固定時刻にupdateされること" do
              expect(evc.used_at).to be_within(1.second).of(fixed_now)
            end

            it "oneTimePasswordSessionのレコード数が1増えること" do
              expect(OneTimePasswordVerifiedSession.count).to eq(before_session_count + 1)
            end

            it "oneTimePasswordSessionのexpires_atが固定時刻の30分後" do
              expect(session_record.expires_at).to be_within(1.second).of(fixed_now + 30.minutes)
            end

            it "token_digestが作成されること" do
              expect(session_record.token_digest).to be_present
            end

            it "emailが保存されていること" do
              expect(session_record.email).to eq(email)
            end

            it "200 next_url: /sign_up を返すこと" do
              expect(response).to have_http_status(:ok)
              expect(json).to include("next_url" => "/sign_up")
            end

            it "cookiesが返答に含まれること" do
              raw_token = response.cookies["otp_verified_sessions"]
              expect(raw_token).to be_present

              record = OneTimePasswordVerifiedSession.order(created_at: :desc).find_by!(email: email)
              expect(Digest::SHA256.hexdigest(raw_token)).to eq(record.token_digest)

              set_cookie = response.headers["Set-Cookie"].to_s

              otp_cookie_str = set_cookie.split("\n").find { |line| line.include?("otp_verified_sessions=") } ||
                              set_cookie.split(",").find { |part| part.include?("otp_verified_sessions=") } ||
                              set_cookie
              expect(otp_cookie_str).to be_present

              expect(otp_cookie_str).to match("httponly")

              cookie_expires_time = otp_cookie_str.match(/expires=([^;]+);/)

              expires_time = Time.httpdate(cookie_expires_time[1])
              expect(expires_time).to be_within(1.minute).of(record.expires_at.utc)
            end
          end
        end

        context "evcが使用済みの時" do
          before do
            FactoryBot.create(
              :email_verification_code,
              email: email,
              code_digest: BCrypt::Password.create(raw_code),
              expires_at: fixed_now + 5.minutes,
              used_at: fixed_now - 1.day
            )
            post_email_verification
          end

          it "422 invalid" do
            expect_invalid_422!
          end
        end
      end

      context "evcが期限切れの時" do
        before do
          FactoryBot.create(
            :email_verification_code,
            email: email,
            code_digest: BCrypt::Password.create(raw_code),
            expires_at: fixed_now - 1.second,
            used_at: nil
          )
          post_email_verification
        end

        it "422 invalid" do
          expect_invalid_422!
        end
      end
    end

    context "emailのevcが存在しない時" do
      before { post_email_verification }

      it "422 invalid" do
        expect_invalid_422!
      end
    end
  end

  describe "パラメータにemailがない時" do
    let(:request_params) { { verification_code: raw_code } }

    before { post_email_verification }

    it "422 invalid" do
      expect_invalid_422!
    end
  end

  describe "emailが空文字の時" do
    let(:request_params) { { email: "", verification_code: raw_code } }

    before { post_email_verification }

    it "422 invalid" do
      expect_invalid_422!
    end
  end

  describe "パラメータにcodeがない時" do
    let(:request_params) { { email: email } }

    before do
      FactoryBot.create(
        :email_verification_code,
        email: email,
        code_digest: BCrypt::Password.create(raw_code),
        expires_at: Time.current + 5.minutes,
        used_at: nil
      )
      post_email_verification
    end

    it "422 invalid" do
      expect_invalid_422!
    end
  end

  describe "codeが空文字の時" do
    let(:request_params) { { email: email, verification_code: "" } }

    before do
      FactoryBot.create(
        :email_verification_code,
        email: email,
        code_digest: BCrypt::Password.create(raw_code),
        expires_at: Time.current + 5.minutes,
        used_at: nil
      )
      post_email_verification
    end

    it "422 invalid" do
      expect_invalid_422!
    end
  end
end
