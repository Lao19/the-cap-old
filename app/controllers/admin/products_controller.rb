class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: [:show, :edit, :update, :destroy]
  before_action :load_reference_data, only: [:new, :edit, :create, :update]
  
  # Items per page for pagination
  PER_PAGE = 20
  
  def index
    @products = Product.all
    
    # Apply search filters if present
    if params[:search].present?
      search_term = "%#{params[:search]}%"
      @products = @products.where("sku LIKE ? OR description LIKE ? OR short_description LIKE ?", 
                                 search_term, search_term, search_term)
    end
    
    # Apply reference data filters
    @products = @products.where(material_id: params[:material_id]) if params[:material_id].present?
    @products = @products.where(material_grade_id: params[:material_grade_id]) if params[:material_grade_id].present?
    @products = @products.where(thread_type_id: params[:thread_type_id]) if params[:thread_type_id].present?
    @products = @products.where(head_type_id: params[:head_type_id]) if params[:head_type_id].present?
    @products = @products.where(point_type_id: params[:point_type_id]) if params[:point_type_id].present?
    @products = @products.where(finish_id: params[:finish_id]) if params[:finish_id].present?
    @products = @products.where(drive_type_id: params[:drive_type_id]) if params[:drive_type_id].present?
    @products = @products.where(measurement_system: params[:measurement_system]) if params[:measurement_system].present?
    
    # Get total count for pagination
    @total_count = @products.count
    
    # Apply sorting
    sort_column = params[:sort] || 'sku'
    sort_direction = params[:direction] || 'asc'
    @products = @products.order("#{sort_column} #{sort_direction}")
    
    # Apply pagination
    @page = (params[:page] || 1).to_i
    @total_pages = (@total_count.to_f / PER_PAGE).ceil
    @products = @products.limit(PER_PAGE).offset((@page - 1) * PER_PAGE)
    
    # Load reference data for filters
    @materials = Material.all
    @material_grades = MaterialGrade.all
    @thread_types = ThreadType.all
    @head_types = HeadType.all
    @point_types = PointType.all
    @finishes = Finish.all
    @drive_types = DriveType.all
  end
  
  def show
  end
  
  def new
    @product = Product.new
  end
  
  def edit
  end
  
  def create
    @product = Product.new(product_params)
    
    if @product.save
      redirect_to admin_product_path(@product), notice: 'Product was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def update
    if @product.update(product_params)
      # Handle image removal
      if params[:remove_images].present?
        params[:remove_images].each do |image_id|
          image = @product.images.find_by(id: image_id)
          image.purge if image
        end
      end
      
      redirect_to admin_product_path(@product), notice: 'Product was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @product.destroy
    redirect_to admin_products_path, notice: 'Product was successfully deleted.'
  end
  
  def delete_image
    @product = Product.find(params[:id])
    image = @product.images.find(params[:image_id])
    image.purge
    redirect_to edit_admin_product_path(@product), notice: 'Image was successfully removed.'
  end
  
  private
  
  def set_product
    # Try to find by ID first (if it's a number)
    if params[:id].to_i.to_s == params[:id]
      @product = Product.find(params[:id])
    else
      # If not a number, try to find by SKU
      @product = Product.find_by!(sku: params[:id])
    end
  end
  
  def load_reference_data
    @materials = Material.all
    @material_grades = MaterialGrade.all
    @thread_types = ThreadType.all
    @head_types = HeadType.all
    @point_types = PointType.all
    @finishes = Finish.all
    @drive_types = DriveType.all
    @categories = Category.all
  end
  
  def product_params
    params.require(:product).permit(
      :sku, :description, :short_description, :material_id, :material_grade_id,
      :thread_type_id, :head_type_id, :point_type_id, :finish_id, :drive_type_id,
      :length, :thread_length, :active, :measurement_system, category_ids: [], images: []
    )
  end
end 