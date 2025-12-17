require 'rails_helper'

RSpec.describe "Api::V1::Evolves", type: :request do
  describe "POST /evolve" do
    subject(:post_evolve) do
      post "/api/v1/evolve"
    end

    context "ユーザーが認証済みのとき" do
      include_context "with signed in user"
      let(:monster) do
        FactoryBot.create(
          :monster,
          max_experience: 100
        )
      end
      let(:monster2) do
        FactoryBot.create(
          :monster,
          name: "Test Monster",
          description: "A test2 monster",
          image_url: "test2.png",
          max_experience: 100
        )
      end

      let!(:evolve_path) do
        FactoryBot.create(
          :evolve_path,
          evolve_from: monster,
          evolve_to: monster2,
          activity_genre: activity_genres[0]
        )
      end

      let(:users_monster) do
      FactoryBot.create(
        :users_monster,
        user: user,
        monster: monster,
        alive: true,
        current_experience: 100,
        evolvable: true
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
        ].map { |attrs| FactoryBot.create(:activity_genre, attrs) }
      end

      let!(:users_monsters_activity_genres) do
        activity_genres.map do |genre|
          FactoryBot.create(
            :users_monsters_activity_genre,
            users_monster: users_monster,
            activity_genre: genre,
            experience: 0
          )
        end
      end
      context "活動ジャンルのmealが一番高かったとき" do
        before do
          meal_record = UsersMonstersActivityGenre.find_by!(
            users_monster_id: users_monster.id,
            activity_genre_id: 1)
          meal_record.update!(experience: 99)
        end

        it "モンスターのidが2番目に作られたidになる" do
          post_evolve
          users_monster.reload

          expect(users_monster.monster_id).to eq(monster2.id)
        end
        it "モンスターの現在の経験値が0になる" do
          post_evolve
          users_monster.reload

          expect(users_monster.current_experience).to eq(0)
        end

        it "進化可能フラグがfalseになる" do
          post_evolve
          users_monster.reload

          expect(users_monster.evolvable).to eq(false)
        end

        it "進化後モンスターの情報を含むJSONを200 OKで返す" do
          post_evolve

          expect(response).to have_http_status(:ok)

          body = JSON.parse(response.body)
          expect(body).to eq(
            "default_name" => monster2.name,
            "description"  => monster2.description,
            "image_url"    => monster2.image_url
          )
        end
      end
      context "現在の経験値が200のとき" do
        before do
          users_monster.update!(current_experience: 200, evolvable: true)
        end
        it "モンスターの現在の経験値が100になる" do
          post_evolve
          users_monster.reload

          expect(users_monster.current_experience).to eq(100)
        end

        it "進化可能フラグがtrueになる" do
          post_evolve
          users_monster.reload

          expect(users_monster.evolvable).to eq(true)
        end
      end
    end
    context "ユーザーが未認証のとき" do
        it_behaves_like "unauthorized request"
    end
  end
end
