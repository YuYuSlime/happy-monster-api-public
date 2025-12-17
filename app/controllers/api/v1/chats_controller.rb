class Api::V1::ChatsController < ApplicationController
    skip_before_action :verify_authenticity_token
    before_action :authenticate_user!

    def index
        user = current_user

        chats = user.chats


        growths_grouped = user.growths.group_by(&:chat_id)
        result = chats.map do |c|
            growths_for_chat = growths_grouped[c.id] || []
            {
              chat_id: c.id,
              content: c.content,
              growths: growths_for_chat.map do |g|
                {
                        users_monster_id:  g.users_monster_id,
                        activity_genre_id: g.activity_genre_id,
                        experience:        g.experience
                    }
                end
            }
        end


        render json: { chats: result }, status: :ok
    end
    def create
            raw_message = params[:message]

            if raw_message.nil?
                render json: {
                    error: "message parameter is required"
                }, status: :bad_request
                return
            end

            message = raw_message.to_s

                if message.length > 50
      render json: {
        error: "text exceeds the limitation",
        max_length: 50,
        actual_length: message.length
      }, status: :unprocessable_entity
      return
                end

        user = current_user

        chat = user.chats.build(content: message)

        unless chat.save
        render json: { error: "failed to save chat", messages: chat.errors.full_messages },
                status: :unprocessable_entity
        return
        end
            response_format = {
                type: :json_schema,
                json_schema: {
                    name: "ActivityArray",
                    strict: true,
                    schema: {
                    type: "object",
                    properties: {
                        activities: {
                        type: "array",
                        items: {
                            type: "object",
                            properties: {
                                genre: {
                                    type: "string",
                                    enum: %w[meal sleep study sport hobby chill exception]
                                },
                                score: {
                                    type: "integer",
                                    minimum: 1,
                                    maximum: 5
                            }
                            },
                            required: %w[genre score],
                            additionalProperties: false
                        }
                        }
                    },
                    required: [ "activities" ],
                    additionalProperties: false
                  }
              }
            }

            prompt = <<~PROMPT
            <Main Prompt>
            ユーザーの入力を分類し、genreとscoreを持つオブジェクトの配列jsonにして返して。
            活動ジャンル: meal/sleep/study/sport/hobby/chill/exception
            どれにも分類できなかった場合はexceptionにする。
            scoreはその活動から得られた経験値を5段階にして評価。
            入力が複数の分類に該当する場合には複数の活動ジャンルオブジェクトを返す。
            要素が1つだとしても、後続の処理の単純化のために配列で返すこと。
            </Main Prompt>
            <Response Examples>
            input example: {"role": "user", "content": "ゲームの個人開発を進めた。キャラクターとステータスを表示できるようになった。"}
            expected output:#{' '}
            [{"genre": "study",
             "score": "4"},
             {"genre": "hobby",
             "score": "2"}
             ]
            </Response Examples>
            PROMPT
        begin
            chat_completion = OPENAI_CLIENT.chat.completions.create(
            messages: [
                { role: "system", content: prompt },
                { role: "user", content: message }
            ],
            model: "gpt-4.1-nano-2025-04-14",
            response_format: response_format,
            temperature: 0
            )

            content = chat_completion[:choices][0][:message][:content]
            content_obj = JSON.parse(content)
            activities_arr = content_obj["activities"] || []

            users_monster = UsersMonster.find_by(user_id: user.id, alive: true)
            unless users_monster
              return render json: { error: "Alive monster not found for current user" }, status: :not_found
            end

            # 活動ジャンルごとの経験値を取得
            users_monsters_activity_genres_records = UsersMonstersActivityGenre
                         .where(users_monster_id: users_monster.id)

            activity_genre_ids_hash = {
            "meal"  => 1,
            "sleep" => 2,
            "study" => 3,
            "sport" => 4,
            "hobby" => 5,
            "chill" => 6
            }

            sorted_users_monsters_activity_genres_records = users_monsters_activity_genres_records.index_by(&:activity_genre_id)


            growths_array = []
            classification_failed = false

            ActiveRecord::Base.transaction do
                activities_arr.each do |activity|
                    genre = activity["genre"]
                    score = activity["score"].to_i
                    genre_id = activity_genre_ids_hash[genre]
                    unless genre_id
                        classification_failed = true
                        raise ActiveRecord::Rollback
                    end

                    sumag_record = sorted_users_monsters_activity_genres_records[genre_id]
                        current_genre_exp = sumag_record.experience.to_i
                        added_exp = current_genre_exp + score
                    sumag_record.update!(experience: added_exp)

                    # 現在の合計経験値を取得

                    current_total_exp = users_monster.current_experience

                    monster_master_exp = users_monster.monster.max_experience
                    if current_total_exp >= monster_master_exp
                        users_monster.update!(evolvable: true)
                    end

                    users_monster.update!(current_experience: current_total_exp + score)

                    g = { users_monster_id: users_monster.id, activity_genre_id: genre_id, experience: score, chat_id: chat.id }
                    Growth.create!(g)

                    growths_array << { users_monster_id: users_monster.id, activity_genre_id: genre_id, experience: score }
                end
            end

            output_growths_array = classification_failed ? [] : growths_array

            puts(chat_completion)
            render json: { chat: { chat_id: chat.id, content: chat.content, growths: output_growths_array } }, status: :ok
        rescue
            render json: { error: "failed to execute to get OpenAI's response" },
             status: :bad_gateway
        end
    end
end
