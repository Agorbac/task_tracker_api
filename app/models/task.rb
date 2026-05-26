class Task < ApplicationRecord
  has_many :task_tags, dependent: :destroy
  has_many :tags, through: :task_tags
  has_many :task_instances, dependent: :destroy

  validates :title, presence: true
  validates :start_date, presence: true

  enum :recurrence_type, {
    not_repeating: 0,
    daily: 1,
    monthly_day: 2,
    specific_dates: 3,
    even_odd: 4
  }

  validate :validate_recurrence_params

  private

  def validate_recurrence_params
    case recurrence_type
    when 'daily'
      errors.add(:recurrence_params, 'must include valid interval') unless recurrence_params['interval'].to_i.positive?
    when 'monthly_day'
      days = recurrence_params['days']
      unless days.is_a?(Array) && days.any? && days.all? do |d|
        (1..31).include?(d.to_i)
      end
        errors.add(:recurrence_params,
                   'must include valid days array')
      end
    when 'specific_dates'
      dates = recurrence_params['dates']
      errors.add(:recurrence_params, 'must include dates array') unless dates.is_a?(Array) && dates.any?
      if dates.is_a?(Array)
        invalid_dates = dates.reject { |d| d.to_s.match?(/\A\d{4}-\d{2}-\d{2}\z/) }
        errors.add(:recurrence_params, 'dates must be in YYYY-MM-DD format') if invalid_dates.any?
      end
    when 'even_odd'
      errors.add(:recurrence_params, 'must include type (even/odd)') unless %w[even
                                                                               odd].include?(recurrence_params['type'])
    end
  end
end
