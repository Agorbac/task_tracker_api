module Api
  module V1
    class TaskInstancesController < ApplicationController
      include ErrorHandling

      def update
        task = Task.find(params.expect(:task_id))
        date = params.require(:date)

        instance = TaskInstanceUpdateService.new(task, date, instance_params).call

        render json: { message: 'Instance updated', instance: instance }
      end

      private

      def instance_params
        params.permit(:status, :time_override)
      end
    end
  end
end
