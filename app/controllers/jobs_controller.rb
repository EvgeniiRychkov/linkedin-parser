class JobsController < ApplicationController
  def index
    @jobs = Job.includes(:company).order(created_at: :desc)
  end

  def update_status
    @job = Job.find(params[:id])
    @job.update(status: params[:status])

    render json: { status: @job.status }
  end
end
