class Admin::CategoriesController < Admin::BaseController
  before_action :set_category, only: [:show, :edit, :update, :destroy]
  before_action :set_category_for_image, only: [:remove_image]
  
  def index
    @categories = Category.root_categories.order(display_order: :asc, name: :asc)
    @category = Category.new
  end
  
  def show
    @subcategories = @category.subcategories.order(display_order: :asc, name: :asc)
    @new_subcategory = Category.new(parent_id: @category.id)
  end
  
  def create
    @category = Category.new(category_params)
    
    if @category.save
      if @category.parent_id.present?
        redirect_to admin_category_path(@category.parent_id), notice: "Subcategory was successfully created."
      else
        redirect_to admin_categories_path, notice: "Category was successfully created."
      end
    else
      if @category.parent_id.present?
        @category_parent = Category.find(@category.parent_id)
        @subcategories = @category_parent.subcategories.order(display_order: :asc, name: :asc)
        @new_subcategory = @category
        render :show, status: :unprocessable_entity
      else
        @categories = Category.root_categories.order(display_order: :asc, name: :asc)
        render :index, status: :unprocessable_entity
      end
    end
  end
  
  def update
    if @category.update(category_params)
      if @category.parent_id.present?
        redirect_to admin_category_path(@category.parent_id), notice: "Subcategory was successfully updated."
      else
        redirect_to admin_categories_path, notice: "Category was successfully updated."
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    parent_id = @category.parent_id
    @category.destroy
    
    if parent_id.present?
      redirect_to admin_category_path(parent_id), notice: "Category was successfully deleted."
    else
      redirect_to admin_categories_path, notice: "Category was successfully deleted."
    end
  end
  
  def remove_image
    image = @category.images.find_by(id: params[:id])
    if image
      image.purge
      redirect_to admin_category_path(@category), notice: "Image was successfully removed."
    else
      redirect_to admin_category_path(@category), alert: "Image could not be found."
    end
  end
  
  private
  
  def set_category
    @category = Category.find(params[:id])
  end

  def set_category_for_image
    @category = Category.find(params[:category_id])
  end
  
  def category_params
    params.require(:category).permit(:name, :parent_id, :is_visible, :display_order, :meta_title, :meta_description, images: [])
  end
end 