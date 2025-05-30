class CatalogController < ApplicationController
  def index
    # If filters are applied, show products instead of categories
    if filter_params.present?
      @products = filter_products
      @products_by_length = @products.page(params[:page]).per(25)
      @breadcrumb_parents = []
      render :product_list
      return
    end

    # Get top-level categories (measurement systems)
    @categories = Category.visible
                         .where(parent_id: nil)
                         .order(display_order: :asc, name: :asc)
  end
  
  def show
    @category = Category.find(params[:id])
    
    # Build breadcrumb data
    @breadcrumb_parents = []
    parent_id = @category.parent_id
    while parent_id.present?
      parent = Category.find(parent_id)
      @breadcrumb_parents.unshift({ title: parent.name, path: catalog_path(parent) })
      parent_id = parent.parent_id
    end
    
    # Get subcategories
    @subcategories = Category.visible.where(parent_id: @category.id).order(display_order: :asc, name: :asc)
    
    # Get products for this category
    @products = Product.active
                      .joins(:product_categories)
                      .where(product_categories: { category_id: @category.id })
                      .order(:length)
    @products_by_length = @products.page(params[:page]).per(25)
  end

  def show_product
    # Try to find by ID first (if it's a number)
    if params[:id].to_i.to_s == params[:id]
      @product = Product.find(params[:id])
    else
      # If not a number, try to find by SKU
      @product = Product.find_by!(sku: params[:id])
    end
    
    # Get the first category of the product for breadcrumb and sidebar
    @category = @product.categories.first
    
    # Build breadcrumb data
    @breadcrumb_parents = []
    if @category
      parent_id = @category.parent_id
      while parent_id.present?
        parent = Category.find(parent_id)
        @breadcrumb_parents.unshift({ title: parent.name, path: catalog_path(parent) })
        parent_id = parent.parent_id
      end
      @breadcrumb_parents << { title: @category.name, path: catalog_path(@category) }
    end
    
    # Get related products (same category, different sizes)
    if @category
      @related_products = Product.active
                                .joins(:product_categories)
                                .where(product_categories: { category_id: @category.id })
                                .where.not(id: @product.id)
                                .limit(5)
                                .order(:length)
    else
      @related_products = []
    end
  end

  # Endpoints for dynamic filter options
  def length_options
    measurement_system = params[:measurement_system]
    lengths = Product.active
                    .where(measurement_system: measurement_system)
                    .distinct
                    .pluck(:length_str)
                    .compact
                    .sort
    
    render json: lengths.map { |length| { id: length, name: length } }
  end

  def thread_length_options
    measurement_system = params[:measurement_system]
    thread_lengths = Product.active
                           .where(measurement_system: measurement_system)
                           .distinct
                           .pluck(:thread_length_str)
                           .compact
                           .sort
    
    render json: thread_lengths.map { |length| { id: length, name: length } }
  end

  def diameter_options
    measurement_system = params[:measurement_system]
    diameters = Product.active
                      .where(measurement_system: measurement_system)
                      .distinct
                      .pluck(:diameter_str)
                      .compact
                      .sort
    
    render json: diameters.map { |diameter| { id: diameter, name: diameter } }
  end

  def material_grade_options
    if params[:material_id].present?
      grades = MaterialGrade.where(material_id: params[:material_id])
                           .order(:name)
    else
      grades = MaterialGrade.includes(:material)
                           .order('materials.name, material_grades.name')
    end
    
    respond_to do |format|
      format.json do
        render json: grades.map { |grade| { id: grade.id, name: grade.name } },
               content_type: 'application/json',
               layout: false
      end
      format.html do
        head :no_content
      end
    end
  end

  private

  def filter_params
    params.permit(
      :measurement_system,
      :length,
      :thread_length,
      :diameter,
      :material_id,
      :material_grade_id,
      :thread_type_id,
      :head_type_id,
      :point_type_id,
      :finish_id,
      :drive_type_id
    )
  end

  def filter_products
    products = Product.active

    # Apply measurement system filter
    if filter_params[:measurement_system].present?
      products = products.where(measurement_system: filter_params[:measurement_system])
    end

    # Apply measurement filters
    products = products.where(length_str: filter_params[:length]) if filter_params[:length].present?
    products = products.where(thread_length_str: filter_params[:thread_length]) if filter_params[:thread_length].present?
    products = products.where(diameter_str: filter_params[:diameter]) if filter_params[:diameter].present?

    # Apply other filters
    products = products.where(material_id: filter_params[:material_id]) if filter_params[:material_id].present?
    products = products.where(material_grade_id: filter_params[:material_grade_id]) if filter_params[:material_grade_id].present?
    products = products.where(thread_type_id: filter_params[:thread_type_id]) if filter_params[:thread_type_id].present?
    products = products.where(head_type_id: filter_params[:head_type_id]) if filter_params[:head_type_id].present?
    products = products.where(point_type_id: filter_params[:point_type_id]) if filter_params[:point_type_id].present?
    products = products.where(finish_id: filter_params[:finish_id]) if filter_params[:finish_id].present?
    products = products.where(drive_type_id: filter_params[:drive_type_id]) if filter_params[:drive_type_id].present?

    products
  end
end 