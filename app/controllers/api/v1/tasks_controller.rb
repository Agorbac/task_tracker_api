module Api
  module V1
    class TasksController < ApplicationController
      include ErrorHandling

      before_action :set_task, only: %i[show update destroy]

      def index
        start_date = params.require(:start_date)
        end_date = params.require(:end_date)

        occurrences = DailyTasksQuery.new(start_date, end_date).call
        occurrences.select! { |occ| occ[:status] == params[:status] } if params[:status].present?

        page = [params.fetch(:page, 1).to_i, 1].max
        per_page = [params.fetch(:per_page, 20).to_i, 100].min
        total_count = occurrences.size
        total_pages = (total_count.to_f / per_page).ceil

        records = occurrences.slice((page - 1) * per_page, per_page) || []

        response.headers.merge!({
                                  'X-Page' => page.to_s,
                                  'X-Per-Page' => per_page.to_s,
                                  'X-Total-Count' => total_count.to_s,
                                  'X-Total-Pages' => total_pages.to_s
                                })

        render json: TaskOccurrenceSerializer.render(records)
      end

      def show
        render json: TaskSerializer.render(@task)
      end

      def create
        task = TaskCreationService.new(task_params).call
        render json: TaskSerializer.render(task), status: :created
      end

      def update
        task = TaskUpdateService.new(@task, task_params).call
        render json: TaskSerializer.render(task)
      end

      def destroy
        @task.destroy!
        head :no_content
      end

      private

      def set_task
        @task = Task.find(params.expect(:id))
      end

      def task_params
        params.expect(
          task: [:title, :description, :start_date, :recurrence_type,
                 { tag_ids: [], recurrence_params: {} }]
        )
      end
    end
  end
end
