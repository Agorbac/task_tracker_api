class TaskInstanceUpdateService
  def initialize(task, date, params)
    @task = task
    @date = date.to_date
    @params = params
  end

  def call
    instance = @task.task_instances.find_or_initialize_by(date: @date)

    if @params.key?(:status)
      begin
        instance.status = @params[:status]
      rescue ArgumentError => e
        instance.errors.add(:status, e.message)
      end
    end

    instance.time_override = @params[:time_override] if @params.key?(:time_override)

    raise ActiveRecord::RecordInvalid, instance if instance.errors.any?

    instance.save!
    instance
  end
end
