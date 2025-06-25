class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  
  def index
    @users = User.all.order(role: :asc, email: :asc)
  end
  
  def show
  end
  
  def edit
  end
  
  def update
    # Remove password param if blank so Devise doesn't require it
    if params[:user][:password].blank?
      params[:user].delete(:password)
    end
    if @user.update(user_params)
      redirect_to admin_user_path(@user), notice: 'User was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @user.destroy
    redirect_to admin_users_path, notice: 'User was successfully deleted.'
  end
  
  def new
    @user = User.new
  end
  
  def create
    @user = User.new(user_params)
    if @user.save
      redirect_to admin_user_path(@user), notice: "User was successfully created. Temporary password: #{@user.password}" # Optionally show password
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  private
  
  def set_user
    @user = User.find(params[:id])
  end
  
  def user_params
    params.require(:user).permit(:email, :role, :password, :company_identifier, :assigned_seller)
  end
end 