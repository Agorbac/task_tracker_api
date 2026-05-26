class TaskSerializer < Blueprinter::Base
  identifier :id

  fields :title, :description, :start_date, :recurrence_type, :recurrence_params, :created_at, :updated_at

  field :tags do |task, _options|
    task.tags.map(&:name)
  end
end
