class CatalogController < ApplicationController
  def index
    # Start with all active products for sidebar options
    @products = Product.active

    # Apply search filter if present
    if params[:search].present?
      search_term = "%#{params[:search]}%"
      @products = @products.where("sku LIKE ? OR description LIKE ? OR short_description LIKE ?", 
                                 search_term, search_term, search_term)
      @products_by_length = @products.order(:length).page(params[:page]).per(25)
      @breadcrumb_parents = []
      return
    end

    # Apply measurement system filter if present
    if params[:measurement_system].present?
      @products = @products.where(measurement_system: params[:measurement_system].to_i)
    end
    
    # Apply additional filters if present
    if params[:diameter].present?
      @products = @products.where(diameter_str: params[:diameter])
    end
    
    if params[:length].present?
      @products = @products.where(length_str: params[:length])
    end
    
    if params[:thread_length].present?
      @products = @products.where(thread_length_str: params[:thread_length])
    end
    
    if params[:material_id].present?
      @products = @products.where(material_id: params[:material_id])
    end
    
    if params[:material_grade_id].present?
      @products = @products.where(material_grade_id: params[:material_grade_id])
    end
    
    if params[:thread_type_id].present?
      @products = @products.where(thread_type_id: params[:thread_type_id])
    end
    
    if params[:head_type_id].present?
      @products = @products.where(head_type_id: params[:head_type_id])
    end
    
    if params[:point_type_id].present?
      @products = @products.where(point_type_id: params[:point_type_id])
    end
    
    if params[:finish_id].present?
      @products = @products.where(finish_id: params[:finish_id])
    end
    
    if params[:drive_type_id].present?
      @products = @products.where(drive_type_id: params[:drive_type_id])
    end
    
    # Log the query and count for debugging
    Rails.logger.debug "Filter SQL: #{@products.to_sql}"
    Rails.logger.debug "Product count: #{@products.count}"

    # Get available options for each filter based on current product set
    @available_options = {
      # Get available measurement systems
      measurement_systems: [
        { id: 0, name: 'Imperial' },
        { id: 1, name: 'Metric' }
      ].select { |system| 
        @products.where(measurement_system: system[:id]).exists?
      },
      materials: Material.where(id: @products.distinct.pluck(:material_id)).order(:name),
      material_grades: MaterialGrade.where(id: @products.distinct.pluck(:material_grade_id)).order(:name),
      thread_types: ThreadType.where(id: @products.distinct.pluck(:thread_type_id)).order(:name),
      head_types: HeadType.where(id: @products.distinct.pluck(:head_type_id)).order(:name),
      point_types: PointType.where(id: @products.distinct.pluck(:point_type_id)).order(:name),
      finishes: Finish.where(id: @products.distinct.pluck(:finish_id)).order(:name),
      drive_types: DriveType.where(id: @products.distinct.pluck(:drive_type_id)).order(:name)
    }

    # Get available measurements if measurement system is selected
    if params[:measurement_system].present?
      @available_options[:diameters] = @products.distinct.pluck(:diameter_str).compact.sort
      @available_options[:lengths] = @products.distinct.pluck(:length_str).compact.sort
      @available_options[:thread_lengths] = @products.distinct.pluck(:thread_length_str).compact.sort
    end

    # If we have any filters selected, show the product list
    if params[:measurement_system].present? || params[:diameter].present? || params[:length].present? || 
       params[:thread_length].present? || params[:material_id].present? || params[:material_grade_id].present? ||
       params[:thread_type_id].present? || params[:head_type_id].present? || params[:point_type_id].present? ||
       params[:finish_id].present? || params[:drive_type_id].present?
      
      @products_by_length = @products.order(:length).page(params[:page]).per(25)
      @breadcrumb_parents = []
    end

    # Get categories for display when no filters are selected
    @categories = Category.visible
                         .where(parent_id: nil)
                         .order(display_order: :asc, name: :asc)

    respond_to do |format|
      format.html
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("flash", partial: "shared/flash"),
          turbo_stream.update("product_list", partial: "catalog/product_list")
        ]
      end
    end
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

    respond_to do |format|
      format.html
      format.turbo_stream do
        render turbo_stream: [
          turbo_stream.update("flash", partial: "shared/flash"),
          turbo_stream.update("product_table", partial: "shared/catalog/product_table", locals: { products: @products_by_length })
        ]
      end
    end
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
  def material_options
    # Get products based on current filters
    products = Product.active
    
    # Apply all current filters
    products = apply_filters(products)
    
    # Get available materials for current product set
    materials = Material.where(id: products.distinct.pluck(:material_id))
                       .order(:name)
    
    render json: materials.map { |material| { id: material.id, name: material.name } }
  end

  def material_grade_options
    # Get products based on current filters
    products = Product.active
    
    # Apply all current filters
    products = apply_filters(products)
    
    # Get available material grades for current product set
    grades = MaterialGrade.where(id: products.distinct.pluck(:material_grade_id))
                         .order(:name)
    
    render json: grades.map { |grade| { id: grade.id, name: grade.name } }
  end

  def thread_type_options
    products = Product.active
    products = apply_filters(products)
    types = ThreadType.where(id: products.distinct.pluck(:thread_type_id))
                     .order(:name)
    render json: types.map { |type| { id: type.id, name: type.name } }
  end

  def head_type_options
    products = Product.active
    products = apply_filters(products)
    types = HeadType.where(id: products.distinct.pluck(:head_type_id))
                   .order(:name)
    render json: types.map { |type| { id: type.id, name: type.name } }
  end

  def point_type_options
    products = Product.active
    products = apply_filters(products)
    types = PointType.where(id: products.distinct.pluck(:point_type_id))
                    .order(:name)
    render json: types.map { |type| { id: type.id, name: type.name } }
  end

  def finish_options
    products = Product.active
    products = apply_filters(products)
    finishes = Finish.where(id: products.distinct.pluck(:finish_id))
                    .order(:name)
    render json: finishes.map { |finish| { id: finish.id, name: finish.name } }
  end

  def drive_type_options
    products = Product.active
    products = apply_filters(products)
    types = DriveType.where(id: products.distinct.pluck(:drive_type_id))
                    .order(:name)
    render json: types.map { |type| { id: type.id, name: type.name } }
  end

  def dependent_length_options
    measurement_system = params[:measurement_system].to_i
    diameter = params[:diameter]
    thread_length = params[:thread_length]
    
    # Start with products for the selected measurement system
    products = Product.active.where(measurement_system: measurement_system)
    
    # Apply other filters
    products = products.where(diameter_str: diameter) if diameter.present? && diameter != ""
    products = products.where(thread_length_str: thread_length) if thread_length.present? && thread_length != ""
    
    # Get available lengths for current product set
    lengths = products.distinct.pluck(:length_str).compact.sort
    
    render json: lengths.map { |length| { id: length, name: length } }
  end

  def dependent_diameter_options
    measurement_system = params[:measurement_system].to_i
    length = params[:length]
    thread_length = params[:thread_length]
    
    # Start with products for the selected measurement system
    products = Product.active.where(measurement_system: measurement_system)
    
    # Apply other filters
    products = products.where(length_str: length) if length.present? && length != ""
    products = products.where(thread_length_str: thread_length) if thread_length.present? && thread_length != ""
    
    # Get available diameters for current product set
    diameters = products.distinct.pluck(:diameter_str).compact.sort
    
    render json: diameters.map { |diameter| { id: diameter, name: diameter } }
  end

  def dependent_thread_length_options
    measurement_system = params[:measurement_system].to_i
    length = params[:length]
    diameter = params[:diameter]
    
    # Start with products for the selected measurement system
    products = Product.active.where(measurement_system: measurement_system)
    
    # Apply other filters
    products = products.where(length_str: length) if length.present? && length != ""
    products = products.where(diameter_str: diameter) if diameter.present? && diameter != ""
    
    # Get available thread lengths for current product set
    thread_lengths = products.distinct.pluck(:thread_length_str).compact.sort
    
    render json: thread_lengths.map { |length| { id: length, name: length } }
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
      :drive_type_id,
      :commit
    ).reject { |_, v| v.blank? }
  end

  def filter_products
    products = Product.active

    # Apply measurement system filter
    if filter_params[:measurement_system].present?
      products = products.where(measurement_system: filter_params[:measurement_system].to_i)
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

    # Log the SQL query for debugging
    Rails.logger.debug "Filter SQL: #{products.to_sql}"

    products.order(:length)
  end

  def apply_filters(products)
    # Apply measurement system filter if present
    if params[:measurement_system].present?
      products = products.where(measurement_system: params[:measurement_system].to_i)
    end
    
    # Apply measurement filters
    products = products.where(diameter_str: params[:diameter]) if params[:diameter].present?
    products = products.where(length_str: params[:length]) if params[:length].present?
    products = products.where(thread_length_str: params[:thread_length]) if params[:thread_length].present?
    
    # Apply other filters
    products = products.where(material_id: params[:material_id]) if params[:material_id].present?
    products = products.where(material_grade_id: params[:material_grade_id]) if params[:material_grade_id].present?
    products = products.where(thread_type_id: params[:thread_type_id]) if params[:thread_type_id].present?
    products = products.where(head_type_id: params[:head_type_id]) if params[:head_type_id].present?
    products = products.where(point_type_id: params[:point_type_id]) if params[:point_type_id].present?
    products = products.where(finish_id: params[:finish_id]) if params[:finish_id].present?
    products = products.where(drive_type_id: params[:drive_type_id]) if params[:drive_type_id].present?
    
    products
  end
end 