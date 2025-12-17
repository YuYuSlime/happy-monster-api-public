class AddColumnToGrowths < ActiveRecord::Migration[8.0]
  def up
    add_reference :growths, :chat, null: false, foreign_key: true
  end
  def down
    remove_reference :growths, :chat, foreign_key: true
  end
end
