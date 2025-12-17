# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_12_14_161846) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "activity_genres", force: :cascade do |t|
    t.string "activity", limit: 12
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "chats", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "content", limit: 50
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_chats_on_user_id"
  end

  create_table "email_verification_codes", force: :cascade do |t|
    t.string "email", null: false
    t.string "code_digest", null: false
    t.datetime "expires_at", null: false
    t.datetime "sent_at"
    t.datetime "used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "evolve_paths", force: :cascade do |t|
    t.bigint "evolve_from_id", null: false
    t.bigint "evolve_to_id", null: false
    t.bigint "activity_genre_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["activity_genre_id"], name: "index_evolve_paths_on_activity_genre_id"
    t.index ["evolve_from_id"], name: "index_evolve_paths_on_evolve_from_id"
    t.index ["evolve_to_id"], name: "index_evolve_paths_on_evolve_to_id"
  end

  create_table "growths", force: :cascade do |t|
    t.bigint "users_monster_id", null: false
    t.bigint "activity_genre_id", null: false
    t.integer "experience", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "chat_id", null: false
    t.index ["activity_genre_id"], name: "index_growths_on_activity_genre_id"
    t.index ["chat_id"], name: "index_growths_on_chat_id"
    t.index ["users_monster_id"], name: "index_growths_on_users_monster_id"
  end

  create_table "monsters", force: :cascade do |t|
    t.string "name", limit: 12
    t.string "description"
    t.string "image_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "max_experience", default: 0
  end

  create_table "one_time_password_verified_sessions", force: :cascade do |t|
    t.string "email", null: false
    t.string "token_digest", null: false
    t.datetime "expires_at", null: false
    t.datetime "used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_one_time_password_verified_sessions_on_token_digest", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name", limit: 12, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  create_table "users_monsters", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "monster_id", null: false
    t.integer "current_experience", default: 0, null: false
    t.boolean "alive", default: true, null: false
    t.string "nickname"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "evolvable", default: false, null: false
    t.index ["monster_id"], name: "index_users_monsters_on_monster_id"
    t.index ["user_id"], name: "index_users_monsters_on_user_id"
    t.index ["user_id"], name: "index_users_monsters_on_user_id_alive", unique: true, where: "(alive = true)"
  end

  create_table "users_monsters_activity_genres", force: :cascade do |t|
    t.bigint "users_monster_id", null: false
    t.bigint "activity_genre_id", null: false
    t.integer "experience", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["activity_genre_id"], name: "index_users_monsters_activity_genres_on_activity_genre_id"
    t.index ["users_monster_id"], name: "index_users_monsters_activity_genres_on_users_monster_id"
  end

  add_foreign_key "chats", "users"
  add_foreign_key "evolve_paths", "activity_genres"
  add_foreign_key "evolve_paths", "monsters", column: "evolve_from_id"
  add_foreign_key "evolve_paths", "monsters", column: "evolve_to_id"
  add_foreign_key "growths", "activity_genres"
  add_foreign_key "growths", "chats"
  add_foreign_key "growths", "users_monsters"
  add_foreign_key "users_monsters", "monsters"
  add_foreign_key "users_monsters", "users"
  add_foreign_key "users_monsters_activity_genres", "activity_genres"
  add_foreign_key "users_monsters_activity_genres", "users_monsters"
end
