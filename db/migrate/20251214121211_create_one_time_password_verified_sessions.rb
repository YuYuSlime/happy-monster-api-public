class CreateOneTimePasswordVerifiedSessions < ActiveRecord::Migration[8.0]
  def up
    create_table :one_time_password_verified_sessions do |t|
      t.string   :email,        null: false
      t.string   :token_digest, null: false
      t.datetime :expires_at,   null: false
      t.datetime :used_at

      t.timestamps

      t.index :token_digest, unique: true
    end
  end

  def down
    drop_table :one_time_password_verified_sessions
  end
end
