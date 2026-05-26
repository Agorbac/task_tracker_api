FactoryBot.define do
  factory :task do
    title { Faker::Lorem.sentence(word_count: 3) }
    description { Faker::Lorem.paragraph }
    start_date { Time.current }
    recurrence_type { 'daily' }
    recurrence_params { { 'interval' => 1 } }

    trait :not_repeating do
      recurrence_type { 'not_repeating' }
      recurrence_params { {} }
    end

    trait :monthly_day do
      recurrence_type { 'monthly_day' }
      recurrence_params { { 'days' => [1, 15] } }
    end

    trait :specific_dates do
      recurrence_type { 'specific_dates' }
      recurrence_params { { 'dates' => %w[2026-06-01 2026-06-15] } }
    end

    trait :even_odd do
      recurrence_type { 'even_odd' }
      recurrence_params { { 'type' => 'even' } }
    end
  end
end
