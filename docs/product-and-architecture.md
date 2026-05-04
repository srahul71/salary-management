# Product and Architecture Notes

## Persona

The primary user is an HR manager who needs to maintain employee salary data and answer compensation questions quickly. The UI therefore prioritizes a dense operations surface: form, latest employee list, and salary insights are visible together.

## Core Decisions

- Rails owns validation, persistence, and aggregate salary calculations.
- React owns the interactive HR workflow, using JSON endpoints for CRUD and insights.
- PostgreSQL is used because country/title aggregate queries and indexed lookups are central to the assessment.
- Salary is stored as integer cents to avoid floating point drift.
- Employee records include `active` so insights can ignore departed employees without deleting history.
- Salary changes create `SalaryRevision` rows so compensation changes are auditable.

## Data Model

```mermaid
erDiagram
  Department ||--o{ Employee : has
  Employee ||--o{ SalaryRevision : records
  Department {
    string name
    string code
  }
  Employee {
    string employee_code
    string first_name
    string last_name
    string email
    string job_title
    string country
    bigint salary_cents
    date hired_on
    boolean active
  }
  SalaryRevision {
    bigint previous_salary_cents
    bigint revised_salary_cents
    date effective_on
    string reason
  }
```

## Performance Considerations

- `employees.country, employees.job_title` is indexed for the average salary by title in country.
- `employees.country, employees.salary_cents` is indexed for country-level salary metrics.
- The seed script uses `upsert_all` batches instead of `find_or_create_by!` loops.
- The UI only loads the latest 50 employees by default, which keeps the table responsive for a 10,000 employee dataset.

## Trade-Offs

- The React UI is importmap-based to avoid a second build pipeline. In a larger product I would consider Vite or Next.js once routing, client-side testing, and richer component composition become important.
- Employee deletion is hard delete for the assignment requirement. In production, I would usually prefer soft deletion for HR records.
- Countries and job titles are constants for a focused assessment. In production, they would likely be database-backed reference data with admin management.
