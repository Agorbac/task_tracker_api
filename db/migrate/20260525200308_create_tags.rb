class CreateTags < ActiveRecord::Migration[8.1]
def change
    create_table :tags do |t|
      t.string :name, null: false
      t.boolean :is_system, default: false, null: false

      t.timestamps
    end
    add_index :tags, :name, unique: true
  end
end
