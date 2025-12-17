require 'rails_helper'

RSpec.describe "Api::V1::Chats", type: :request do
  describe "POST /api/v1/chats" do
    let(:monster) do
      FactoryBot.create(
        :monster,
        name: "Test Monster",
        description: "A test monster",
        image_url: "test.png",
        max_experience: 100
      )
    end

    let!(:monster2) { FactoryBot.create(:monster, name: "ヒナ") }

    let(:users_monster) do
      FactoryBot.create(
        :users_monster,
        user: user,
        monster: monster,
        alive: true,
        current_experience: 0,
        nickname: "test"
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

    let(:request_message) { message }
    let(:request_params)  { { message: request_message } }

    subject(:post_chat) do
      post "/api/v1/chats", params: request_params, as: :json
    end

    context "ユーザーが認証済みのとき" do
      include_context "with signed in user"

      context "メッセージが50文字以内のとき" do
        let(:message) { "a" * 50 }
        let(:chat_completion_response) do
        end
          # OpenAIの返答のスタブ
          before do
            allow(OPENAI_CLIENT)
              .to receive_message_chain(:chat, :completions, :create)
              .and_return(chat_completion_response)
          end

        context "かつ OpenAI が活動ジャンルを正常に分類できたとき" do
            # OpenAIが6つのジャンルを含む分類を返した想定
            let (:chat_completion_response) do
             {
              choices: [
                {
                  message: {
                    content: %({"activities":[{"genre":"meal","score":5},{"genre":"sleep","score":4},{"genre":"study","score":3},{"genre":"sport","score":2},{"genre":"hobby","score":1},{"genre":"chill","score":5}]})
                  }
                }
              ]
            }
          end

          context "モンスターの経験値が95のとき" do
            before do
            users_monster.update!(current_experience: 95)
            end
            it "モンスターが進化可能になる" do
              post_chat
              users_monster.reload

              expect(users_monster.evolvable).to eq(true)
            end
          end

          it "Chat が作成される" do
            expect { post_chat }.to change(Chat, :count).by(1)
          end

          it "UsersMonster と活動ジャンルの経験値が更新される" do
            post_chat
            users_monster.reload

            expect(users_monster.current_experience).to eq(20)

            meal_record  = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 1
            )
            sleep_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 2
            )
            study_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 3
            )
            sport_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 4
            )
            hobby_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 5
            )
            chill_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 6
            )

            expect(meal_record.experience).to  eq(5)
            expect(sleep_record.experience).to eq(4)
            expect(study_record.experience).to eq(3)
            expect(sport_record.experience).to eq(2)
            expect(hobby_record.experience).to eq(1)
            expect(chill_record.experience).to eq(5)
          end

          it "各活動ジャンル分の Growth が作成される" do
            post_chat
            chat = Chat.last

            growths = Growth.where(chat_id: chat.id).order(:activity_genre_id)
            expect(growths.size).to eq(6)
            expect(growths.map(&:experience)).to eq([ 5, 4, 3, 2, 1, 5 ])
            expect(growths.map(&:users_monster_id).uniq).to eq([ users_monster.id ])
          end

          it "200 OK と Chat および Growth 情報を含む JSON を返す" do
            post_chat
            chat = Chat.last

            expect(response).to have_http_status(:ok)

            expected_growth_message = {
              "chat" => {
                "chat_id" => chat.id,
                "content" => message,
                "growths" => [
                  {
                    "users_monster_id" => users_monster.id,
                    "activity_genre_id" => 1,
                    "experience" => 5
                  },
                  {
                    "users_monster_id" => users_monster.id,
                    "activity_genre_id" => 2,
                    "experience" => 4
                  },
                  {
                    "users_monster_id" => users_monster.id,
                    "activity_genre_id" => 3,
                    "experience" => 3
                  },
                  {
                    "users_monster_id" => users_monster.id,
                    "activity_genre_id" => 4,
                    "experience" => 2
                  },
                  {
                    "users_monster_id" => users_monster.id,
                    "activity_genre_id" => 5,
                    "experience" => 1
                  },
                  {
                    "users_monster_id" => users_monster.id,
                    "activity_genre_id" => 6,
                    "experience" => 5
                  }
                ]
              }
            }

            body = JSON.parse(response.body)
            expect(body).to eq(expected_growth_message)
          end
        end

        context "かつ OpenAI が活動ジャンルを分類できないとき" do
          let(:chat_completion_response) do
           {
              choices: [
                {
                  message: {
                    content: %({"activities":[{"genre":"meal","score":3},{"genre":"exception","score":1},{"genre":"meal","score":5}]})
                  }
                }
              ]
            }
          end

          it "Chat が作成される" do
            expect { post_chat }.to change(Chat, :count).by(1)
          end

          it "UsersMonster と活動ジャンルの経験値は更新されない" do
            post_chat
            users_monster.reload

            expect(users_monster.current_experience).to eq(0)

            meal_record  = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 1
            )
            sleep_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 2
            )
            study_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 3
            )
            sport_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 4
            )
            hobby_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 5
            )
            chill_record = UsersMonstersActivityGenre.find_by(
              users_monster_id: users_monster.id,
              activity_genre_id: 6
            )

            expect(meal_record.experience).to  eq(0)
            expect(sleep_record.experience).to eq(0)
            expect(study_record.experience).to eq(0)
            expect(sport_record.experience).to eq(0)
            expect(hobby_record.experience).to eq(0)
            expect(chill_record.experience).to eq(0)
          end

          it "Growth は作成されない" do
            post_chat
            chat = Chat.last

            growths = Growth.where(chat_id: chat.id).order(:activity_genre_id)
            expect(growths.size).to eq(0)
          end

          it "200 OK と空の growths を含む JSON を返す" do
            post_chat
            chat = Chat.last

            expect(response).to have_http_status(:ok)

            expected_growth_message = {
              "chat" => {
                "chat_id" => chat.id,
                "content" => message,
                "growths" => []
              }
            }

            body = JSON.parse(response.body)
            expect(body).to eq(expected_growth_message)
          end
        end

        context "かつ OpenAI クライアントがエラーを投げたとき" do
          before do
            allow(OPENAI_CLIENT)
              .to receive_message_chain(:chat, :completions, :create)
              .and_raise(StandardError.new("openai error"))
          end

          it "Chat が作成される" do
            expect { post_chat }.to change(Chat, :count).by(1)
          end

          it "Growth は作成されない" do
            post_chat
            chat = Chat.last

            growths = Growth.where(chat_id: chat.id).order(:activity_genre_id)
            expect(growths.size).to eq(0)
          end

          it "502 Bad Gateway とエラーメッセージを返す" do
            post_chat

            expect(response).to have_http_status(:bad_gateway)

            body = JSON.parse(response.body)
            expect(body["error"]).to eq "failed to execute to get OpenAI's response"
          end
        end
      end

      context "メッセージが50文字を超えるとき" do
        let(:message) { "a" * 51 }

        it "Chat は作成されない" do
          expect { post_chat }.not_to change(Chat, :count)
        end

        it "422 Unprocessable Entity と文字数超過のエラーメッセージを返す" do
          post_chat

          expect(response).to have_http_status(:unprocessable_entity)

          body = JSON.parse(response.body)
          expect(body["error"]).to eq "text exceeds the limitation"
        end
      end

      context "message パラメータが含まれていないとき" do
        let(:request_params) { { not_message: "a" * 50 } }

        it "Chat は作成されない" do
          expect { post_chat }.not_to change(Chat, :count)
        end

        it "400 Bad Request とパラメータ不足のエラーメッセージを返す" do
          post_chat

          expect(response).to have_http_status(:bad_request)

          body = JSON.parse(response.body)
          expect(body["error"]).to eq "message parameter is required"
        end
      end
    end

    context "ユーザーが未認証のとき" do
      let(:message) { "a" * 50 }
      let(:user) { FactoryBot.create(:user, name: "tester") }

      it "Chat は作成されない" do
        expect { post_chat }.not_to change(Chat, :count)
      end

      it "401 Unauthorized と認証エラーメッセージを返す" do
        post_chat

        expect(response).to have_http_status(:unauthorized)

        body = JSON.parse(response.body)
        expect(body["error"]).to eq "user is unauthorized"
      end
    end
  end
end
