class CreateMonsters < ActiveRecord::Migration[8.0]
  def up
    create_table :monsters do |t|
      t.string :name, limit: 12
      t.string :description
      t.string :image_url

      t.timestamps
    end
  end
  def down
    drop_table :monsters
  end
end
