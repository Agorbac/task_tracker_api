class TaskOccurrenceSerializer < Blueprinter::Base
  fields :task_id, :title, :description, :date, :time, :status, :instance_id

  field :tags do |occurrence, _options|
    occurrence[:tags].map(&:name)
  end
end
