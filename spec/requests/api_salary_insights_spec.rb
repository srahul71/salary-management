require "rails_helper"

RSpec.describe "Api::SalaryInsights", type: :request do
  it "returns salary insights for a country and job title" do
    create(:employee, country: "India", job_title: "Software Engineer", salary_cents: 100_00)
    create(:employee, country: "India", job_title: "Software Engineer", salary_cents: 200_00)

    get "/api/salary_insights", params: { country: "India", job_title: "Software Engineer" }

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to include(
      "employee_count" => 2,
      "min_salary_cents" => 100_00,
      "max_salary_cents" => 200_00,
      "average_salary_cents" => 150_00,
      "average_job_title_salary_cents" => 150_00
    )
  end
end
