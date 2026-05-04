class CreateEmployees < ActiveRecord::Migration[8.1]
  def change
    create_table :employees do |t|
      t.string :employee_code, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :email, null: false
      t.string :job_title, null: false
      t.string :country, null: false
      t.bigint :salary_cents, null: false
      t.string :currency, null: false, default: "USD"
      t.date :hired_on, null: false
      t.references :department, null: false, foreign_key: true
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :employees, :employee_code, unique: true
    add_index :employees, :email, unique: true
    add_index :employees, [ :country, :job_title ]
    add_index :employees, [ :country, :salary_cents ]
  end
end
