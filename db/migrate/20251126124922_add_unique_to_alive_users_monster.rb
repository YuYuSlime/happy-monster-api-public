class AddUniqueToAliveUsersMonster < ActiveRecord::Migration[8.0]
  def up
    add_index :users_monsters,
              :user_id,
              unique: true,
              where: "alive = TRUE",
              name: "index_users_monsters_on_user_id_alive"
  end

  def down
    remove_index :users_monsters,
                 name: "index_users_monsters_on_user_id_alive"
  end
end
