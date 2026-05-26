class CreateTaskInstances < ActiveRecord::Migration[8.1]
def change
    create_table :task_instances do |t|
      t.references :task, null: false, foreign_key: true
      t.date :date, null: false
      t.integer :status, default: 0, null: false
      t.datetime :time_override

      t.timestamps
    end
    add_index :task_instances, [:task_id, :date], unique: true
  end
end
