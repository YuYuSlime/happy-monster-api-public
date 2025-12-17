class ChangeNotNullToUsers < ActiveRecord::Migration[8.0]
  def up
    change_column_null :users, :email, false
    change_column_null :users, :password_digest, false
    change_column_null :users, :name, false
  end
  def down
    change_column_null :users, :email, true
    change_column_null :users, :password_digest, true
    change_column_null :users, :name, true
  end
end
