FactoryBot.define do
  factory :task_instance do
    association :task
    date { Date.current }
    status { 'pending' }
    time_override { nil }
  end
end
