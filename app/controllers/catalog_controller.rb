class CatalogController < ApplicationController
  def index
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
    
    # Determine which measurement system enum to use based on the top-level category
    # Find the top-level category by traversing up the parent chain
    current_category = @category
    while current_category.parent_id.present?
      current_category = Category.find(current_category.parent_id)
    end
    
    @system_enum = current_category.name.downcase.include?("metric") ? 1 : 0
    
    # If this is a leaf category (no subcategories), show products
    if @subcategories.empty?
      # Get products for this category
      @products = Product.active
                        .joins(:product_categories)
                        .where(product_categories: { category_id: @category.id })
                        .order(:length)
      
      # Apply filters if provided
      if params[:material_id].present?
        @products = @products.where(material_id: params[:material_id])
        @material = Material.find(params[:material_id])
      end
      
      if params[:thread_type_id].present?
        @products = @products.where(thread_type_id: params[:thread_type_id])
        @thread_type = ThreadType.find(params[:thread_type_id])
      end
      
      if params[:head_type_id].present?
        @products = @products.where(head_type_id: params[:head_type_id])
        @head_type = HeadType.find(params[:head_type_id])
      end
      
      if params[:drive_type_id].present?
        @products = @products.where(drive_type_id: params[:drive_type_id])
        @drive_type = DriveType.find(params[:drive_type_id])
      end
      
      # Get available filters based on the products in this category
      @available_materials = Material.joins(:products)
                                   .where(products: { id: @products.select(:id) })
                                   .distinct
                                   .order(:name)
      
      @available_thread_types = ThreadType.joins(:products)
                                        .where(products: { id: @products.select(:id) })
                                        .distinct
                                        .order(:name)
      
      @available_head_types = HeadType.joins(:products)
                                     .where(products: { id: @products.select(:id) })
                                     .distinct
                                     .order(:name)
      
      @available_drive_types = DriveType.joins(:products)
                                       .where(products: { id: @products.select(:id) })
                                       .distinct
                                       .order(:name)
      
      # Group products by length for display
      @products_by_length = @products.group_by(&:length)
      
      render :product_list
    end
  end
end 