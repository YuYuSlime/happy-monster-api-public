class CreateActivityGenres < ActiveRecord::Migration[8.0]
  def change
    create_table :activity_genres do |t|
      t.string :activity, limit: 12

      t.timestamps
    end
  end
end
