require "rails_helper"

RSpec.describe "Api::V1::CurrentMonsters", type: :request do
  describe "GET /api/v1/current_monster" do
    let(:params) do
      {
        user: {
          email: email,
          password: password
        }
      }
    end
    subject do
      get "/api/v1/current_monster", as: :json
    end

    let(:user_a) { FactoryBot.create(:user, name: "User A") }
    let(:user_b) { FactoryBot.create(:user, name: "User B") }
    let(:user_c) { FactoryBot.create(:user, name: "User C") }

    # Aの持つaliveなモンスターM
    let!(:users_monster_m_alive) do
      FactoryBot.create(
        :users_monster,
        :with_random_activity_genres,
        user: user_a,
      )
    end

    # Aの持つaliveでないモンスターN
    let!(:users_monster_n_dead) do
      FactoryBot.create(
        :users_monster,
        :with_random_activity_genres,
        user: user_a,
        alive: false
      )
    end

    # Bの持つaliveなモンスターO
    let!(:users_monster_o_alive) do
      FactoryBot.create(
        :users_monster,
        :with_random_activity_genres,
        user: user_b
      )
    end

    # Cの持つaliveでないモンスターN
    let!(:users_monster_p_dead) do
      FactoryBot.create(
        :users_monster,
        :with_random_activity_genres,
        user: user_c,
        alive: false,
      )
    end

    context "認証しているとき" do
      include_context "with signed in user"

      context "モンスターを持つユーザーAのとき" do
        let (:user) { user_a }
        it "returns 200 and the current user's alive monster M info only" do
          subject

          expect(response).to have_http_status(:ok)

          body = JSON.parse(response.body)

          expect(body["nickname"]).to eq(users_monster_m_alive.nickname)
          expect(body["current_experience"]).to eq(users_monster_m_alive.current_experience)

          activities = body["activities"]
          expect(activities.size).to eq(6)

          activities.each do |activity_obj|
            genre = ActivityGenre.find(activity_obj["activity_genre_id"])
            expect(activity_obj["activity_name"]).to eq(genre.activity)
              umag = UsersMonstersActivityGenre.find_by!(
                users_monster: users_monster_m_alive,
                activity_genre: genre
              )
              expect(activity_obj["activity_name"]).to eq(genre.activity)
              expect(activity_obj["experience"]).to eq(umag.experience)
          end

          specie = body["specie_data"]
          expect(specie["image_url"]).to eq(users_monster_m_alive.monster.image_url)
          expect(specie["max_experience"]).to eq(users_monster_m_alive.monster.max_experience)
        end
      end
      context "モンスターを持たないユーザーcのとき" do
        let(:user) { user_c }
        it "returns 404 and an Alive monster not found error" do
          subject
          expect(response).to have_http_status(:not_found)

          body = JSON.parse(response.body)
          expect(body["error"]).to eq("alive monster not found")
        end
      end
    end
    context "ユーザーが認証していないとき" do
      let(:email) { user_a.email }
      let(:password) { "wrong_password" }
        it_behaves_like "unauthorized request"
    end
  end
end
