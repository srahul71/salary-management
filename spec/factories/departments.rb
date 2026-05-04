FactoryBot.define do
  factory :department do
    sequence(:name) { |n| "Engineering #{n}" }
    sequence(:code) { |n| "ENG#{n}" }
  end
end
