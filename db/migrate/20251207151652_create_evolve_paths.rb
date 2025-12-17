class CreateEvolvePaths < ActiveRecord::Migration[8.0]
  def up
    create_table :evolve_paths do |t|
      t.references :evolve_from, null: false, foreign_key: { to_table: :monsters }
      t.references :evolve_to, null: false, foreign_key: { to_table: :monsters }
      t.references :activity_genre, null: false, foreign_key: true

      t.timestamps
    end
  end
  def down
    drop_table :evolve_paths
  end
end
