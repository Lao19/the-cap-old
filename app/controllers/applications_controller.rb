class ApplicationsController < ApplicationController
  def new
    @application = Application.new
  end

  def create
    @application = Application.new(application_params)
    @application.status = :pending

    if @application.save
      redirect_to root_path, notice: 'Your application has been submitted successfully! We will review it and contact you soon.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def application_params
    params.require(:application).permit(:first_name, :last_name, :company_name, :email, :phone)
  end
end
