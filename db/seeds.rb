departments = [
  [ "Engineering", "ENG" ],
  [ "Product", "PROD" ],
  [ "Design", "DES" ],
  [ "People Operations", "HR" ],
  [ "Finance", "FIN" ],
  [ "Customer Success", "CS" ]
]

Department.upsert_all(
  departments.map { |name, code| { name:, code:, created_at: Time.current, updated_at: Time.current } },
  unique_by: :index_departments_on_code
)

department_ids = Department.pluck(:code, :id).to_h
first_names = Rails.root.join("db/seed_data/first_names.txt").read.split
last_names = Rails.root.join("db/seed_data/last_names.txt").read.split

country_salary_multiplier = {
  "Australia" => 1.06,
  "Canada" => 1.02,
  "Germany" => 0.98,
  "India" => 0.42,
  "United Kingdom" => 0.95,
  "United States" => 1.18
}

job_salary_base = {
  "Software Engineer" => 95_000,
  "Senior Software Engineer" => 135_000,
  "Engineering Manager" => 160_000,
  "Product Manager" => 128_000,
  "Designer" => 105_000,
  "QA Engineer" => 88_000,
  "DevOps Engineer" => 122_000,
  "HR Business Partner" => 92_000
}

department_for_title = {
  "Software Engineer" => "ENG",
  "Senior Software Engineer" => "ENG",
  "Engineering Manager" => "ENG",
  "Product Manager" => "PROD",
  "Designer" => "DES",
  "QA Engineer" => "ENG",
  "DevOps Engineer" => "ENG",
  "HR Business Partner" => "HR"
}

now = Time.current
employees = 10_000.times.lazy.map do |index|
  first_name = first_names[index % first_names.length]
  last_name = last_names[(index / first_names.length) % last_names.length]
  job_title = Employee::JOB_TITLES[index % Employee::JOB_TITLES.length]
  country = Employee::COUNTRIES[(index / Employee::JOB_TITLES.length) % Employee::COUNTRIES.length]
  base_salary = job_salary_base.fetch(job_title) * country_salary_multiplier.fetch(country)
  variance = (index % 37) * 850

  {
    employee_code: format("EMP-%05d", index + 1),
    first_name: first_name,
    last_name: last_name,
    email: "employee#{index + 1}@example.com",
    job_title: job_title,
    country: country,
    salary_cents: ((base_salary + variance).round * 100),
    currency: "USD",
    hired_on: Date.new(2016 + (index % 9), 1 + (index % 12), 1 + (index % 27)),
    department_id: department_ids.fetch(department_for_title.fetch(job_title)),
    active: index % 23 != 0,
    created_at: now,
    updated_at: now
  }
end

employees.each_slice(1_000) do |batch|
  Employee.upsert_all(batch, unique_by: :index_employees_on_employee_code)
end
