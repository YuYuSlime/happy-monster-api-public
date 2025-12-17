class CreateUsersMonsters < ActiveRecord::Migration[8.0]
  def change
    create_table :users_monsters do |t|
      t.references :user, null: false, foreign_key: true
      t.references :monster, null: false, foreign_key: true
      t.integer :current_experience, null: false, default: 0
      t.boolean :alive, null: false, default: true
      t.string :nickname

      t.timestamps null: false
    end
  end
end
