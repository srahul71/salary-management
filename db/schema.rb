# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_04_131023) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "departments", force: :cascade do |t|
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_departments_on_code", unique: true
    t.index ["name"], name: "index_departments_on_name", unique: true
  end

  create_table "employees", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "country", null: false
    t.datetime "created_at", null: false
    t.string "currency", default: "USD", null: false
    t.bigint "department_id", null: false
    t.string "email", null: false
    t.string "employee_code", null: false
    t.string "first_name", null: false
    t.date "hired_on", null: false
    t.string "job_title", null: false
    t.string "last_name", null: false
    t.bigint "salary_cents", null: false
    t.datetime "updated_at", null: false
    t.index ["country", "job_title"], name: "index_employees_on_country_and_job_title"
    t.index ["country", "salary_cents"], name: "index_employees_on_country_and_salary_cents"
    t.index ["department_id"], name: "index_employees_on_department_id"
    t.index ["email"], name: "index_employees_on_email", unique: true
    t.index ["employee_code"], name: "index_employees_on_employee_code", unique: true
  end

  create_table "salary_revisions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "effective_on", null: false
    t.bigint "employee_id", null: false
    t.bigint "previous_salary_cents", null: false
    t.string "reason", null: false
    t.bigint "revised_salary_cents", null: false
    t.datetime "updated_at", null: false
    t.index ["employee_id", "effective_on"], name: "index_salary_revisions_on_employee_id_and_effective_on"
    t.index ["employee_id"], name: "index_salary_revisions_on_employee_id"
  end

  add_foreign_key "employees", "departments"
  add_foreign_key "salary_revisions", "employees"
end
