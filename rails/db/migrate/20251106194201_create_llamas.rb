class CreateLlamas < ActiveRecord::Migration[7.2]
  def change
    create_table :llamas do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.integer :hunger
      t.integer :happiness
      t.integer :energy
      t.integer :cleanliness
      t.boolean :is_alive
      t.datetime :last_action_at

      t.timestamps
    end
  end
end
