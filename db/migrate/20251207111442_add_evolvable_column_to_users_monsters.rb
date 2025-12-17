class AddEvolvableColumnToUsersMonsters < ActiveRecord::Migration[8.0]
  def up
    add_column :users_monsters, :evolvable, :boolean, default: false, null: false
  end
end
