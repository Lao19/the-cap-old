class CompanyProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_company_profile, only: [:show, :edit, :update]

  def show
  end

  def edit
    # Store the return path if coming from quote creation
    session[:return_to] = params[:return_to] if params[:return_to].present?
  end

  def update
    if @company_profile.update(company_profile_params)
      # Check if we should return to quote creation
      if session[:return_to].present?
        return_to = session[:return_to]
        session.delete(:return_to)
        redirect_to return_to, notice: 'Company profile was successfully updated.'
      else
        redirect_to company_profile_path, notice: 'Company profile was successfully updated.'
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_company_profile
    @company_profile = current_user.company_profile || current_user.build_company_profile
  end

  def company_profile_params
    params.require(:company_profile).permit(
      :company_name,
      :contact_name,
      :email,
      :phone,
      :address,
      :city,
      :state,
      :zip_code,
      :country
    )
  end
end 