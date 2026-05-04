class SalaryRevision < ApplicationRecord
  belongs_to :employee

  validates :previous_salary_cents, :revised_salary_cents, :effective_on, :reason, presence: true
  validates :previous_salary_cents, :revised_salary_cents,
            numericality: { greater_than: 0, only_integer: true }
end
