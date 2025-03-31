module CatalogHelper
  # Generate a descriptive product title from its categories
  def generate_product_title(product)
    return product.sku if product.categories.empty?
    
    # Get all categories excluding the top-level measurement system category
    category_names = []
    
    product.categories.each do |category|
      # Build the category path
      path = []
      current = category
      
      # Add the current category
      path.unshift(current.name)
      
      # Add all parent categories
      while current.parent
        current = current.parent
        path.unshift(current.name)
      end
      
      # Skip the first element (measurement system) and add the rest
      if path.size > 1
        category_names.concat(path[1..-1])
      end
    end
    
    # Remove duplicates and join with commas
    if category_names.any?
      category_names.uniq.join(", ") + " - " + product.length.to_s + (product.measurement_system == 'inch' ? "in" : "mm")
    else
      product.sku
    end
  end
end 