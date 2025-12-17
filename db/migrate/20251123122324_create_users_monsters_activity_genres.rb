class CreateUsersMonstersActivityGenres < ActiveRecord::Migration[8.0]
  def up
    create_table :users_monsters_activity_genres do |t|
      t.references :users_monster, null: false, foreign_key: true
      t.references :activity_genre, null: false, foreign_key: true
      t.integer :experience

      t.timestamps
    end
  end
  def down
    drop_table :users_monsters_activity_genres
  end
end
