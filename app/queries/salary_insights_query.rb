class SalaryInsightsQuery
  def initialize(scope = Employee.active)
    @scope = scope
  end

  def call(country:, job_title: nil)
    country_scope = @scope.for_country(country)
    job_scope = country_scope.for_job_title(job_title)

    {
      country: country,
      job_title: job_title,
      employee_count: country_scope.count,
      min_salary_cents: country_scope.minimum(:salary_cents).to_i,
      max_salary_cents: country_scope.maximum(:salary_cents).to_i,
      average_salary_cents: average_salary(country_scope),
      average_job_title_salary_cents: job_title.present? ? average_salary(job_scope) : nil,
      department_headcount: department_headcount(country_scope),
      top_job_titles: top_job_titles(country_scope)
    }
  end

  private

  def average_salary(scope)
    scope.average(:salary_cents).to_f.round
  end

  def department_headcount(scope)
    scope.joins(:department)
         .group("departments.name")
         .order(Arel.sql("COUNT(employees.id) DESC"))
         .count
  end

  def top_job_titles(scope)
    scope.group(:job_title)
         .order(Arel.sql("COUNT(id) DESC"))
         .limit(5)
         .count
  end
end
