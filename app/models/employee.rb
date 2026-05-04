class Employee < ApplicationRecord
  belongs_to :department
  has_many :salary_revisions, dependent: :destroy

  COUNTRIES = [
    "Australia",
    "Canada",
    "Germany",
    "India",
    "United Kingdom",
    "United States"
  ].freeze

  JOB_TITLES = [
    "Software Engineer",
    "Senior Software Engineer",
    "Engineering Manager",
    "Product Manager",
    "Designer",
    "QA Engineer",
    "DevOps Engineer",
    "HR Business Partner"
  ].freeze

  validates :employee_code, :first_name, :last_name, :email, :job_title, :country,
            :salary_cents, :currency, :hired_on, presence: true
  validates :employee_code, :email, uniqueness: { case_sensitive: false }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :country, inclusion: { in: COUNTRIES }
  validates :salary_cents, numericality: { greater_than: 0, only_integer: true }

  scope :active, -> { where(active: true) }
  scope :for_country, ->(country) { where(country:) if country.present? }
  scope :for_job_title, ->(job_title) { where(job_title:) if job_title.present? }

  before_validation :normalize_email

  def full_name
    "#{first_name} #{last_name}"
  end

  def salary
    salary_cents.to_d / 100
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
