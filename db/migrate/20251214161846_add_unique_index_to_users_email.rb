class AddUniqueIndexToUsersEmail < ActiveRecord::Migration[8.0]
  def up
    add_index :users, :email, unique: true
  end
  def down
    remove_index :users, :email
  end
end
