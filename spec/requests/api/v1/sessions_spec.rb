require 'rails_helper'

RSpec.describe "Api::V1::Sessions", type: :request do
  describe "POST /api/v1/sign_in" do
    let!(:user) do
      User.create!(
        email: "test@example.com",
        name: "tester",
        password: "password",)
      end

    let(:email)    { "test@example.com" }
    let(:password) { "password" }
    let(:params) do
      {
        user: {
          email: email,
          password: password
        }
      }
    end
    subject(:do_request) do
      post "/api/v1/sign_in", params:, as: :json
    end
    let(:json) { JSON.parse(response.body) }

    let(:expected_credentials_error_json) do
      {
          "code"    => "invalid_credentials",
          "message" => "Sign in failed"
      }
    end
    context "when email and password are valid" do
        it "success to sign in" do
        do_request
        expect(response).to have_http_status(:ok)
        expect(json["next_url"]).to eq("chats")
      end
    end

    context "when email is not valid" do
      let (:email) { "non-exsitent@example.com" }
      it "fails to sign in with non-existent email" do
        do_request
        expect(response).to have_http_status(:bad_request)
        expect(json).to eq(expected_credentials_error_json)
      end
    end
    context "when email exists but password is wrong" do
      let (:password) { "wrongpassword" }
      it "fails to sign in with wrong password" do
        do_request
        expect(response).to have_http_status(:bad_request)
        expect(json).to eq(expected_credentials_error_json)
      end
    end

    context "when email param is missing" do
      let(:params) do
        {
          user: {
            password: password
          }
        }
      end
      it "fails to sign in when email param is missing" do
        do_request
        expect(response).to have_http_status(:bad_request)
        expect(json).to eq(expected_credentials_error_json)
      end
    end

    context "when password param is missing" do
      let(:params) do
        {
          user: {
            email: email
          }
        }
      end
      it "fails to sign in when password param is missing" do
        do_request
        expect(response).to have_http_status(:bad_request)
        expect(json).to eq(expected_credentials_error_json)
      end
    end
  end
end
