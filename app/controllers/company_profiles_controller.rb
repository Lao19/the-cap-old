class CompanyProfilesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_company_profile, only: [:show, :edit, :update]

  def show
  end

  def edit
  end

  def update
    if @company_profile.update(company_profile_params)
      redirect_to company_profile_path, notice: 'Company profile was successfully updated.'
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