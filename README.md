# Salary Management

A minimal salary management tool for an HR manager supporting an organization-sized dataset of 10,000 employees. The app is built with Ruby on Rails, PostgreSQL, RSpec, and a React UI mounted through Rails importmaps.

## Features

- Add, view, update, and delete employees from the UI
- Capture employee name, email, title, country, department, salary, hire date, and active status
- Country-level salary insights: minimum, maximum, average, and employee count
- Job-title average salary within a selected country
- Additional HR context: department headcount and top job-title distribution from the query layer
- Deterministic 10,000 employee seed script using `db/seed_data/first_names.txt` and `db/seed_data/last_names.txt`

## Tech Stack

- Ruby 3.4.8
- Rails 8.1
- PostgreSQL
- React via importmap
- RSpec and FactoryBot

## Setup

```bash
bundle install
bin/rails db:setup
bin/rails server
```

Open `http://localhost:3000`.

If your PostgreSQL user is not the same as your OS user, run with `DATABASE_URL`:

```bash
DATABASE_URL=postgres://postgres:postgres@localhost:5432/salary_management_development bin/rails db:setup
DATABASE_URL=postgres://postgres:postgres@localhost:5432/salary_management_development bin/rails server
```

## Tests

```bash
bundle exec rspec
```

The test suite focuses on the model rules, salary insight query, and employee API workflow.

## Seeding

```bash
bin/rails db:seed
```

The seed script is idempotent and uses `upsert_all` in batches of 1,000 records. It is designed for repeated engineer runs without paying the cost of instantiating 10,000 Active Record objects.

## Product Notes

See [docs/product-and-architecture.md](docs/product-and-architecture.md) and [docs/ai-usage.md](docs/ai-usage.md).
# salary-management
