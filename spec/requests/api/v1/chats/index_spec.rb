require 'rails_helper'

RSpec.describe "Api::V1::Chats", type: :request do
  describe "GET /api/v1/chats" do
    subject do
      get "/api/v1/chats",
      as: :json
    end

    context "ユーザーがサインインしているとき" do
      include_context "with signed in user"
      let!(:users_monster_m_alive) do
          FactoryBot.create(
            :users_monster,
            user: user,
            alive: true
          )
      end

      let!(:users_monster_n_dead) do
        FactoryBot.create(
          :users_monster,
          user: user,
          alive: false
        )
      end

      context "チャットが存在するとき" do
        let!(:activity_genre_meal)  { FactoryBot.create(:activity_genre, :meal) }
        let!(:activity_genre_sleep) { FactoryBot.create(:activity_genre, :sleep) }
        let!(:activity_genre_study) { FactoryBot.create(:activity_genre, :study) }
        let!(:activity_genre_sport) { FactoryBot.create(:activity_genre, :sport) }

        let!(:chat_a1_without_growth) do
          FactoryBot.create(:chat, user: user, content: "A1 without growth")
        end

        let!(:chat_a2_for_m) do
          FactoryBot.create(:chat, user: user, content: "A2 for M")
        end

        let!(:chat_a3_for_n) do
          FactoryBot.create(:chat, user: user, content: "A3 for N")
        end

        let!(:growth_a2_g1) do
          FactoryBot.create(
            :growth,
            users_monster:  users_monster_m_alive,
            activity_genre: activity_genre_meal,
            chat:           chat_a2_for_m,
            experience:     1
          )
        end

        let!(:growth_a2_g2) do
          FactoryBot.create(
            :growth,
            users_monster:  users_monster_m_alive,
            activity_genre: activity_genre_sleep,
            chat:           chat_a2_for_m,
            experience:     2
          )
        end

        let!(:growth_a3_g3) do
          FactoryBot.create(
            :growth,
            users_monster:  users_monster_n_dead,
            activity_genre: activity_genre_study,
            chat:           chat_a3_for_n,
            experience:     3
          )
        end

        let!(:growth_a3_g4) do
          FactoryBot.create(
            :growth,
            users_monster:  users_monster_n_dead,
            activity_genre: activity_genre_sport,
            chat:           chat_a3_for_n,
            experience:     4
          )
        end

        it "ユーザーの全チャットと各チャットに紐づくgrowthが期待どおりに返ること" do
          get "/api/v1/chats", as: :json
          expect(response).to have_http_status(:ok)

          body  = JSON.parse(response.body)
          chats = body["chats"]

          expect(chats.map { |c| c["chat_id"] }).to match_array(
            [ chat_a1_without_growth.id, chat_a2_for_m.id, chat_a3_for_n.id ]
          )

          chat1 = chats.find { |c| c["chat_id"] == chat_a1_without_growth.id }
          expect(chat1["growths"]).to eq([])

          chat2 = chats.find { |c| c["chat_id"] == chat_a2_for_m.id }
          expect(chat2["growths"].size).to eq(2)
          expect(chat2["growths"].map { |g| g["activity_genre_id"] }).to match_array(
            [ activity_genre_meal.id, activity_genre_sleep.id ]
          )
          expect(chat2["growths"].map { |g| g["experience"] }).to match_array([ 1, 2 ])

          chat3 = chats.find { |c| c["chat_id"] == chat_a3_for_n.id }
          expect(chat3["growths"].size).to eq(2)
          expect(chat3["growths"].map { |g| g["activity_genre_id"] }).to match_array(
            [ activity_genre_study.id, activity_genre_sport.id ]
          )
          expect(chat3["growths"].map { |g| g["experience"] }).to match_array([ 3, 4 ])
        end
      end

      context "チャットが存在しないとき" do
        it "200が返りchatsが空配列であること" do
          get "/api/v1/chats", as: :json

          expect(response).to have_http_status(:ok)

          body  = JSON.parse(response.body)
          chats = body["chats"]

          expect(chats).to eq([])
        end
      end
    end

    context "サインインしていないとき" do
        it_behaves_like "unauthorized request"
    end
  end
end
