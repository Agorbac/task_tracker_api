class CreateTasks < ActiveRecord::Migration[8.1]
def change
    create_table :tasks do |t|
      t.string :title, null: false
      t.text :description
      t.integer :recurrence_type, default: 0, null: false
      t.jsonb :recurrence_params, default: {}, null: false

      t.timestamps
    end
    add_index :tasks, :recurrence_params, using: :gin
  end
end
