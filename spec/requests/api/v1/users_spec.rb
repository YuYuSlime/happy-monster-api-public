require "rails_helper"

RSpec.describe "Api::V1::Users", type: :request do
  describe "POST /api/v1/sign_up" do
    let(:raw_token) { "raw-token-for-spec" }
    let(:token_digest) { Digest::SHA256.hexdigest(raw_token) }

    let(:email) { "tester@example.com" }
    let(:name) { "tester" }
    let(:password) { "password123" }

    let(:request_params) { { name: name, password: password } }

    subject(:post_user) do
      post "/api/v1/sign_up", params: request_params, headers: headers
    end

    context "cookiesが同送されたとき" do
      let(:headers) { { "Cookie" => "otp_verified_sessions=#{raw_token}" } }

      context "トークンダイジェストでsesssionsが見つかったとき" do
        let!(:otp_session) do
          FactoryBot.create(
            :one_time_password_verified_session,
            email: email,
            token_digest: token_digest,
            expires_at: expires_at,
            used_at: used_at
          )
        end

        context "トークンの期限が切れていなかったとき" do
          let(:expires_at) { 30.minutes.from_now }

          context "トークンが使われていなかったとき" do
            let(:used_at) { nil }

            context "パラメータにname, passwordが入ってたとき" do
              context "トランザクションに成功したとき" do
                it "userレコードが1増える" do
                  expect { post_user }.to change(User, :count).by(1)
                end

                it "新しく作成されたuserのemailがcookiesから取ってきたものと一致すること" do
                  post_user
                  created_user = User.find_by!(email: email)
                  expect(created_user.email).to eq(email)
                end

                it "nameがパラメータの要素と一致すること" do
                  post_user
                  created_user = User.find_by!(email: email)
                  expect(created_user.name).to eq(name)
                end

                it "passwordがパラメータの要素と一致すること" do
                  post_user
                  created_user = User.find_by!(email: email)
                  expect(created_user.authenticate(password)).to be_truthy
                end

                it "cookiesが消されること" do
                  post_user
                  set_cookie = response.headers["Set-Cookie"].to_s
                  expect(set_cookie).to include("otp_verified_sessions=;")
                end

                it "user.idからsession idが作成されること" do
                  post_user
                  session_key = Rails.application.config.session_options[:key]
                  set_cookie = response.headers["Set-Cookie"].to_s
                  expect(set_cookie).to include("#{session_key}=")
                end

                it "okステータスコードとchatsを含むJSONが返ること" do
                  post_user
                  expect(response).to have_http_status(:ok)
                  body = JSON.parse(response.body)
                  expect(body["next_url"]).to include("chats")
                end
              end

              context "トランザクションでエラーが出たとき" do
                before do
                  FactoryBot.create(:user, email: email)
                end

                it "unprocessable entityが返ること" do
                  post_user
                  expect(response).to have_http_status(:unprocessable_entity)
                  body = JSON.parse(response.body)
                  expect(body["error"]).to eq("invalid_request")
                end
              end
            end

            context "パラメータにnameがないとき" do
              let(:request_params) { { password: password } }

              it "bad_requestが返ること" do
                post_user
                expect(response).to have_http_status(:bad_request)
                body = JSON.parse(response.body)
                expect(body["error"]).to eq("bad_request")
              end
            end

            context "パラメータにpasswordがないとき" do
              let(:request_params) { { name: name } }

              it "bad_requestが返ること" do
                post_user
                expect(response).to have_http_status(:bad_request)
                body = JSON.parse(response.body)
                expect(body["error"]).to eq("bad_request")
              end
            end
          end

          context "トークンが使われていたとき" do
            let(:used_at) { 1.minute.ago }

            it "unprocessable entityが返ること" do
              post_user
              expect(response).to have_http_status(:unprocessable_entity)
              body = JSON.parse(response.body)
              expect(body["error"]).to eq("invalid_verification")
            end
          end
        end

        context "トークンの期限が切れていたとき" do
          let(:expires_at) { 1.minute.ago }
          let(:used_at) { nil }

          it "unprocessable entityが返ること" do
            post_user
            expect(response).to have_http_status(:unprocessable_entity)
            body = JSON.parse(response.body)
            expect(body["error"]).to eq("invalid_verification")
          end
        end
      end

      context "トークンダイジェストでsessionsが見つからなかったとき" do
        it "unprocessable entityが返ること" do
          post_user
          expect(response).to have_http_status(:unprocessable_entity)
          body = JSON.parse(response.body)
          expect(body["error"]).to eq("invalid_verification")
        end
      end
    end

    context "cookiesが同送されなかったとき" do
      let(:headers) { {} }

      it "bad_requestが返ること" do
        post_user
        expect(response).to have_http_status(:bad_request)
        body = JSON.parse(response.body)
        expect(body["error"]).to eq("bad_request")
      end
    end
  end
end
