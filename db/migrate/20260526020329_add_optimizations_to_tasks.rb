class AddOptimizationsToTasks < ActiveRecord::Migration[8.1]
  def change
    add_index :tasks, :start_date
    add_check_constraint :tasks, "jsonb_typeof(recurrence_params) = 'object'", name: "check_recurrence_params_is_object"
  end
end