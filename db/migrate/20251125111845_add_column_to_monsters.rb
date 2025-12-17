class AddColumnToMonsters < ActiveRecord::Migration[8.0]
  def up
    add_column :monsters, :max_experience, :integer, default: 0
  end
  def down
    remove_column :monsters, :max_experience
  end
end
