require 'rails_helper'

RSpec.describe "Api::V1::NewMonsters", type: :request do
  describe "POST /api/v1/new_monster" do
    let(:user) do
      User.create!(
        email: "test@example.com",
        password: "password",
        name: "Tester"
      )
    end
    let!(:monster) do
      Monster.create!(
        id: 1,
        name: "Monster",
        description: "Monster description",
        image_url: "http://example.com/monster.png",
        max_experience: 100
      )
    end
    let!(:activity_genres) do
      [
        { id: 1, activity: "meal" },
        { id: 2, activity: "sleep" },
        { id: 3, activity: "study" },
        { id: 4, activity: "sport" },
        { id: 5, activity: "hobby" },
        { id: 6, activity: "chill" }
      ].map { |attrs| ActivityGenre.create!(attrs) }
    end

    def sign_in_as(user)
      post "/api/v1/sign_in",
        params: {
          user: {
            email: user.email,
            password: "password"
          }
        },
        as: :json
    end

    subject do
      post "/api/v1/new_monster",
        params: params,
        as: :json
    end


    context "when user has no alive monster" do
      context "when signed in" do
        context "with name parameter" do
          it "creates a users_monster and returns 204" do
            sign_in_as(user)

            expect {
              post "/api/v1/new_monster",
                params: { name: "hoge" },
                as: :json
            }.to change(UsersMonster, :count).by(1)

            expect(response).to have_http_status(:no_content)

            users_monster = UsersMonster.last
            expect(users_monster.user_id).to eq(user.id)
            expect(users_monster.monster_id).to eq(1)
            expect(users_monster.current_experience).to eq(0)
            expect(users_monster.alive).to eq(true)
            expect(users_monster.nickname).to eq("hoge")
          end
        end

        context "without name parameter" do
          it "does not create a users_monster and returns 400 name parameter is missing" do
            sign_in_as(user)

            expect {
              post "/api/v1/new_monster",
                params: {},
                as: :json
            }.not_to change(UsersMonster, :count)

            expect(response).to have_http_status(:bad_request)

            body = JSON.parse(response.body)
            expect(body["error"]).to eq("name parameter is missing")
          end
        end
      end

      context "サインインしていないとき" do
        let(:params) { { name: "hoge" } }
          it "モンスターが作成されないこと" do
            expect { subject }.not_to change(UsersMonster, :count)
        end
          it_behaves_like "unauthorized request"
      end
    end

    context "when user already has an alive monster" do
      let!(:existing_alive_monster) do
        UsersMonster.create!(
          user_id: user.id,
          monster_id: monster.id,
          nickname: "Existing Monster",
          alive: true,
          current_experience: 0
        )
      end
      context "when signed in" do
        it "does not create a users_monster and returns 400 alive monster must be unique" do
          sign_in_as(user)

          expect {
            post "/api/v1/new_monster",
              params: { name: "hoge" },
              as: :json
          }.not_to change(UsersMonster, :count)

          expect(response).to have_http_status(:bad_request)

          body = JSON.parse(response.body)
          expect(body["error"]).to eq("alive monster must be unique")
        end
      end
    end
  end
end
