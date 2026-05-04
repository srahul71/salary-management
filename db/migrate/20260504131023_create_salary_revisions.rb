class CreateSalaryRevisions < ActiveRecord::Migration[8.1]
  def change
    create_table :salary_revisions do |t|
      t.references :employee, null: false, foreign_key: true
      t.bigint :previous_salary_cents, null: false
      t.bigint :revised_salary_cents, null: false
      t.date :effective_on, null: false
      t.string :reason, null: false

      t.timestamps
    end

    add_index :salary_revisions, [ :employee_id, :effective_on ]
  end
end
