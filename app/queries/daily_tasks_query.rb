class DailyTasksQuery
  def initialize(start_date, end_date)
    @start_date = start_date.to_date
    @end_date = end_date.to_date
  end

  def call
    tasks = Task.includes(:tags).where(start_date: ..@end_date.end_of_day)
    instances = TaskInstance.where(date: @start_date..@end_date).index_by { |ti| [ti.task_id, ti.date] }

    occurrences = []

    (@start_date..@end_date).each do |date|
      tasks.each do |task|
        next unless occurs_on?(task, date)

        instance = instances[[task.id, date]]

        occurrences << {
          task_id: task.id,
          title: task.title,
          description: task.description,
          date: date,
          time: instance&.time_override || task.start_date,
          status: instance&.status || 'pending',
          instance_id: instance&.id,
          tags: task.tags
        }
      end
    end

    occurrences
  end

  private

  def occurs_on?(task, date)
    task_start_date = task.start_date.to_date
    return false if date < task_start_date

    case task.recurrence_type
    when 'not_repeating'
      task_start_date == date
    when 'daily'
      interval = task.recurrence_params['interval']&.to_i || 1
      days_since_start = (date - task_start_date).to_i
      (days_since_start % interval).zero?
    when 'monthly_day'
      days = task.recurrence_params['days'] || []
      days.map(&:to_i).include?(date.day)
    when 'specific_dates'
      dates = task.recurrence_params['dates'] || []
      dates.map(&:to_s).include?(date.to_s)
    when 'even_odd'
      type = task.recurrence_params['type']
      if type == 'even'
        date.day.even?
      else
        date.day.odd?
      end
    else
      false
    end
  end
end
