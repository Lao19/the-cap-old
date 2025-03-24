class Admin::BaseController < ApplicationController
  layout 'admin'
  before_action :authenticate_user!
  before_action :require_admin_or_employee

  private

  def require_admin_or_employee
    unless current_user.admin? || current_user.employee?
      flash[:alert] = "You are not authorized to access this area."
      redirect_to root_path
    end
  end
end 