class AddNameToUser < ActiveRecord::Migration[8.0]
  def up
    add_column :users, :name, :string, limit: 12
  end
  def down
    remove_column :users, :name
  end
end
