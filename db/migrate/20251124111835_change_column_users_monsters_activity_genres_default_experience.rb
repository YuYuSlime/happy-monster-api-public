class ChangeColumnUsersMonstersActivityGenresDefaultExperience < ActiveRecord::Migration[8.0]
  def up
      change_column_default :users_monsters_activity_genres, :experience, from: nil, to: 0
  end
  def down
       change_column_default :users_monsters_activity_genres, :experience, from: 0, to: nil
  end
end
