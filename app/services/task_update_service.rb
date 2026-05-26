class TaskUpdateService
  def initialize(task, params)
    @task = task
    @params = params
  end

  def call
    Task.transaction do
      @task.title = @params[:title] if @params.key?(:title)
      @task.description = @params[:description] if @params.key?(:description)
      @task.start_date = @params[:start_date] if @params.key?(:start_date)
      @task.recurrence_type = @params[:recurrence_type] if @params.key?(:recurrence_type)
      @task.recurrence_params = @params[:recurrence_params] if @params.key?(:recurrence_params)

      @task.save!

      if @params.key?(:tag_ids)
        @task.tag_ids = @params[:tag_ids]
        @task.save!
      end

      @task
    end
  end
end
