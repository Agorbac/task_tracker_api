class TaskCreationService
  def initialize(params)
    @params = params
  end

  def call
    Task.transaction do
      task = Task.create!(
        title: @params[:title],
        description: @params[:description],
        start_date: @params[:start_date],
        recurrence_type: @params[:recurrence_type] || 'not_repeating',
        recurrence_params: @params[:recurrence_params] || {}
      )

      task.tag_ids = @params[:tag_ids] if @params[:tag_ids].present?

      task.task_instances.create!(date: task.start_date.to_date, status: :pending) if task.not_repeating?

      task
    end
  end
end
