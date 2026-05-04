module Api
  class EmployeesController < ApplicationController
    protect_from_forgery with: :exception

    def index
      employees = Employee.includes(:department)
                          .order(created_at: :desc)
                          .limit(result_limit)

      render json: employees.map { |employee| serialize_employee(employee) }
    end

    def show
      render json: serialize_employee(employee)
    end

    def create
      employee = Employee.new(employee_params)
      employee.employee_code ||= next_employee_code

      if employee.save
        render json: serialize_employee(employee), status: :created
      else
        render json: { errors: employee.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      previous_salary_cents = employee.salary_cents

      if employee.update(employee_params)
        record_salary_revision(employee, previous_salary_cents)
        render json: serialize_employee(employee)
      else
        render json: { errors: employee.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      employee.destroy
      head :no_content
    end

    private

    def employee
      @employee ||= Employee.find(params[:id])
    end

    def result_limit
      params.fetch(:limit, 50).to_i.clamp(1, 200)
    end

    def employee_params
      normalized = params.require(:employee).permit(
        :employee_code,
        :first_name,
        :last_name,
        :email,
        :job_title,
        :country,
        :salary,
        :salary_cents,
        :currency,
        :hired_on,
        :department_id,
        :active
      )

      if normalized[:salary].present?
        normalized[:salary_cents] = (BigDecimal(normalized.delete(:salary).to_s) * 100).to_i
      end

      normalized
    end

    def next_employee_code
      "EMP-#{SecureRandom.hex(4).upcase}"
    end

    def record_salary_revision(employee, previous_salary_cents)
      return if previous_salary_cents == employee.salary_cents

      employee.salary_revisions.create!(
        previous_salary_cents: previous_salary_cents,
        revised_salary_cents: employee.salary_cents,
        effective_on: Date.current,
        reason: "HR salary update"
      )
    end

    def serialize_employee(employee)
      {
        id: employee.id,
        employee_code: employee.employee_code,
        full_name: employee.full_name,
        first_name: employee.first_name,
        last_name: employee.last_name,
        email: employee.email,
        job_title: employee.job_title,
        country: employee.country,
        salary_cents: employee.salary_cents,
        salary: employee.salary.to_s("F"),
        currency: employee.currency,
        hired_on: employee.hired_on,
        department_id: employee.department_id,
        department_name: employee.department.name,
        active: employee.active
      }
    end
  end
end
