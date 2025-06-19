class Admin::CompanyProfilesController < Admin::BaseController
  before_action :set_company_profile, only: [:edit, :update]

  def new
    @company_profile = CompanyProfile.new(user_id: params[:user_id])
  end

  def create
    @company_profile = CompanyProfile.new(company_profile_params)
    
    if @company_profile.save
      redirect_to admin_user_path(@company_profile.user), notice: 'Company profile was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @company_profile.update(company_profile_params)
      redirect_to admin_user_path(@company_profile.user), notice: 'Company profile was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_company_profile
    @company_profile = CompanyProfile.find(params[:id])
  end

  def company_profile_params
    params.require(:company_profile).permit(
      :user_id,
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