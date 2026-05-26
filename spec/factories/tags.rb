FactoryBot.define do
  factory :tag do
    name { Faker::Lorem.unique.word }
    is_system { false }

    trait :system do
      is_system { true }
    end
  end
end
