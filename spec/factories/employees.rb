FactoryBot.define do
  factory :employee do
    association :department
    sequence(:employee_code) { |n| format("EMP-T%04d", n) }
    first_name { "Rahul" }
    last_name { "Sharma" }
    sequence(:email) { |n| "employee#{n}@example.com" }
    job_title { "Software Engineer" }
    country { "India" }
    salary_cents { 7_500_000 }
    currency { "USD" }
    hired_on { Date.new(2022, 1, 15) }
    active { true }
  end
end
