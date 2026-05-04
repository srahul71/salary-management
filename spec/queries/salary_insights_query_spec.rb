require "rails_helper"

RSpec.describe SalaryInsightsQuery do
  it "calculates country salary metrics and job-title average" do
    engineering = create(:department, name: "Engineering", code: "ENG")
    people = create(:department, name: "People Operations", code: "HR")

    create(:employee, department: engineering, country: "India", job_title: "Software Engineer", salary_cents: 100_00)
    create(:employee, department: engineering, country: "India", job_title: "Software Engineer", salary_cents: 200_00)
    create(:employee, department: people, country: "India", job_title: "HR Business Partner", salary_cents: 300_00)
    create(:employee, department: engineering, country: "Canada", job_title: "Software Engineer", salary_cents: 900_00)
    create(:employee, department: engineering, country: "India", job_title: "Software Engineer", salary_cents: 999_00, active: false)

    result = described_class.new.call(country: "India", job_title: "Software Engineer")

    expect(result).to include(
      employee_count: 3,
      min_salary_cents: 100_00,
      max_salary_cents: 300_00,
      average_salary_cents: 200_00,
      average_job_title_salary_cents: 150_00
    )
    expect(result[:department_headcount]).to eq({ "Engineering" => 2, "People Operations" => 1 })
    expect(result[:top_job_titles]).to eq({ "Software Engineer" => 2, "HR Business Partner" => 1 })
  end
end
