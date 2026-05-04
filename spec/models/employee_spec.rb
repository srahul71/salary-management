require "rails_helper"

RSpec.describe Employee, type: :model do
  it "requires HR-critical employee attributes" do
    employee = described_class.new

    expect(employee).not_to be_valid
    expect(employee.errors[:first_name]).to include("can't be blank")
    expect(employee.errors[:country]).to include("can't be blank")
    expect(employee.errors[:salary_cents]).to include("can't be blank")
  end

  it "normalizes email addresses before validation" do
    employee = build(:employee, email: " RAHUL@example.COM ")

    expect(employee).to be_valid
    expect(employee.email).to eq("rahul@example.com")
  end

  it "exposes a full name for employee listings" do
    employee = build(:employee, first_name: "Aisha", last_name: "Patel")

    expect(employee.full_name).to eq("Aisha Patel")
  end
end
