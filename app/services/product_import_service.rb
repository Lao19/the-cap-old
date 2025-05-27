require 'csv'

class ProductImportService
  attr_reader :errors, :processed_count

  def initialize(file_path_or_content)
    @file_path_or_content = file_path_or_content
    @errors = []
    @processed_count = 0
  end

  def process
    if @file_path_or_content.is_a?(String) && File.exist?(@file_path_or_content)
      # Handle file path (for rake tasks)
      CSV.foreach(@file_path_or_content, headers: true) do |row|
        process_row(row)
      end
    else
      # Handle file content (for web uploads)
      CSV.parse(@file_path_or_content, headers: true) do |row|
        process_row(row)
      end
    end

    generate_error_report
    generate_summary
  end

  private

  def process_row(row)
    return if row['DESCRIPCION'].blank?

    begin
      ActiveRecord::Base.transaction do
        # Map product attributes
        product_attrs = map_product_attributes(row)
        
        # Find or create product
        product = Product.find_or_initialize_by(sku: row['CODIGO'])
        product.assign_attributes(product_attrs)
        
        # Handle categories
        handle_categories(product, row['Categoria'], row['Sub-Categoria'])
        
        # Save product
        if product.save
          @processed_count += 1
        else
          raise ActiveRecord::RecordInvalid.new(product)
        end
      end
    rescue StandardError => e
      @errors << { sku: row['CODIGO'], error: e.message }
    end
  end

  def map_product_attributes(row)
    {
      description: row['DESCRIPCION'],
      short_description: extract_short_description(row['DESCRIPCION']),
      measurement_system: determine_measurement_system(row['Size Unit']),
      material_id: find_or_create_reference_data(:material, row['Material'])&.id,
      material_grade_id: find_or_create_reference_data(:material_grade, row['Grado'], row['Material'])&.id,
      thread_type_id: find_or_create_reference_data(:thread_type, row['Tipo de Rosca'])&.id,
      head_type_id: find_or_create_reference_data(:head_type, row['Cabeza'])&.id,
      point_type_id: find_or_create_reference_data(:point_type, row['Punta'])&.id,
      finish_id: find_or_create_reference_data(:finish, row['Acabado'])&.id,
      drive_type_id: find_or_create_reference_data(:drive_type, row['Drive'])&.id,
      length: parse_length(row['Largo']),
      thread_length: parse_length(row['Largo de Rosca']),
      active: true
    }
  end

  def find_or_create_reference_data(type, value, parent_value = nil)
    return nil if value.blank?

    case type
    when :material
      Material.find_or_create_by!(name: value)
    when :material_grade
      return nil if parent_value.blank?
      material = Material.find_by(name: parent_value)
      return nil unless material
      MaterialGrade.find_or_create_by!(name: value, material: material)
    when :thread_type
      ThreadType.find_or_create_by!(name: value)
    when :head_type
      HeadType.find_or_create_by!(name: value)
    when :point_type
      PointType.find_or_create_by!(name: value)
    when :finish
      Finish.find_or_create_by!(name: value)
    when :drive_type
      DriveType.find_or_create_by!(name: value)
    end
  end

  def handle_categories(product, category_name, subcategory_name)
    return if category_name.blank?

    # Clear existing categories
    product.product_categories.destroy_all

    # Find or create main category
    main_category = Category.find_or_create_by!(
      name: category_name,
      parent_id: nil
    )

    # If subcategory exists, find or create it
    if subcategory_name.present?
      subcategory = Category.find_or_create_by!(
        name: subcategory_name,
        parent_id: main_category.id
      )
      ProductCategory.create!(product: product, category: subcategory)
    else
      ProductCategory.create!(product: product, category: main_category)
    end
  end

  def parse_length(length_str)
    return nil unless length_str.present?
    
    # Remove any whitespace
    length_str = length_str.strip
    
    # If it's a fraction
    if length_str.include?('/')
      numerator, denominator = length_str.split('/')
      numerator.to_f / denominator.to_f
    else
      # If it's already a decimal
      length_str.to_f
    end
  end

  def determine_measurement_system(size_unit)
    return :inch if size_unit.blank? || size_unit.upcase.include?('INCH')
    :metric
  end

  def extract_short_description(description)
    return nil unless description.present?
    
    if description.include?('*')
      description.split('*').last.strip
    else
      description
    end
  end

  def generate_error_report
    return if @errors.empty?

    error_file = Rails.root.join('tmp', "import_errors_#{Time.current.strftime('%Y%m%d_%H%M%S')}.csv")
    
    CSV.open(error_file, 'w') do |csv|
      csv << ['SKU', 'Error']
      @errors.each do |error|
        csv << [error[:sku], error[:error]]
      end
    end

    puts "\nError report generated at: #{error_file}"
  end

  def generate_summary
    puts "\nImport Summary:"
    puts "Processed: #{@processed_count} products"
    puts "Errors: #{@errors.size} errors"
  end
end 