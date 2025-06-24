class Admin::ApplicationsController < Admin::BaseController
  before_action :set_application, only: [:show, :approve, :reject]
  
  def index
    @applications = Application.all.order(created_at: :desc)
    
    if params[:status].present?
      @applications = @applications.where(status: params[:status])
    end
  end
  
  def show
  end
  
  def approve
    if @application.approve!
      redirect_to admin_applications_path, notice: "Application approved! User account created successfully."
    else
      redirect_to admin_application_path(@application), alert: "Failed to approve application. Please try again."
    end
  end
  
  def reject
    if @application.reject!
      redirect_to admin_applications_path, notice: "Application rejected."
    else
      redirect_to admin_application_path(@application), alert: "Failed to reject application. Please try again."
    end
  end
  
  private
  
  def set_application
    @application = Application.find(params[:id])
  end
end
