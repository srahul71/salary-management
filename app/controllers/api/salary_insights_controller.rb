module Api
  class SalaryInsightsController < ApplicationController
    def show
      country = params[:country].presence || Employee::COUNTRIES.first
      job_title = params[:job_title].presence

      render json: SalaryInsightsQuery.new.call(country:, job_title:)
    end
  end
end
