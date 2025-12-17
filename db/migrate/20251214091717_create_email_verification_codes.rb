class CreateEmailVerificationCodes < ActiveRecord::Migration[8.0]
  def up
    create_table :email_verification_codes do |t|
      t.string   :email,       null: false
      t.string   :code_digest, null: false
      t.datetime :expires_at,  null: false
      t.datetime :sent_at
      t.datetime :used_at

      t.timestamps
    end
  end
  def down
    drop_table :email_verification_codes
  end
end
