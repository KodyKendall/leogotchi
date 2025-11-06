class CreateActivities < ActiveRecord::Migration[7.2]
  def change
    create_table :activities do |t|
      t.references :user, null: false, foreign_key: true
      t.references :llama, null: false, foreign_key: true
      t.string :action

      t.timestamps
    end
  end
end
