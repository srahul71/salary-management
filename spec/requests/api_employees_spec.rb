require "rails_helper"

RSpec.describe "Api::Employees", type: :request do
  it "creates, updates, lists, and deletes employees" do
    department = create(:department, name: "Engineering", code: "ENG")

    post "/api/employees", params: {
      employee: {
        first_name: "Maya",
        last_name: "Rao",
        email: "maya.rao@example.com",
        job_title: "DevOps Engineer",
        country: "India",
        salary: "120000",
        currency: "USD",
        hired_on: "2024-02-01",
        department_id: department.id,
        active: true
      }
    }

    expect(response).to have_http_status(:created)
    employee_id = response.parsed_body.fetch("id")

    patch "/api/employees/#{employee_id}", params: {
      employee: {
        salary: "130000"
      }
    }

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch("salary_cents")).to eq(13_000_000)
    expect(Employee.find(employee_id).salary_revisions.count).to eq(1)

    get "/api/employees"

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.first.fetch("full_name")).to eq("Maya Rao")

    delete "/api/employees/#{employee_id}"

    expect(response).to have_http_status(:no_content)
    expect(Employee.exists?(employee_id)).to be(false)
  end
end
