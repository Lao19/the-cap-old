class ProductImportService
  attr_reader :errors, :skipped_rows, :processed_count, :language

  def initialize(file_path, language = 'en')
    @file_path = file_path
    @language = language
    @errors = []
    @skipped_rows = []
    @processed_count = 0
    @reference_data = load_reference_data
  end

  def process
    CSV.foreach(@file_path, headers: true) do |row|
      process_row(row)
    end

    generate_error_report
    generate_summary
  end

  private

  def process_row(row)
    return if row['CODIGO'].blank?

    puts "\nProcessing row for SKU: #{row['CODIGO']}"
    puts "Raw row data: #{row.to_h.inspect}"
    puts "Tipo de Rosca value: #{row['Tipo de Rosca'].inspect}"
    
    product_attrs = build_product_attributes(row)
    puts "Built product attributes: #{product_attrs.inspect}"
    
    categories = extract_categories(row)

    begin
      ActiveRecord::Base.transaction do
        # Find or create product
        product = Product.find_or_initialize_by(sku: row['CODIGO'])
        puts "Found/Initialized product: #{product.inspect}"
        
        # Update all attributes
        product.assign_attributes(product_attrs)
        puts "Updated product attributes: #{product.attributes.inspect}"
        
        # Save the product
        if product.save
          puts "Successfully saved product"
        else
          puts "Failed to save product: #{product.errors.full_messages.join(', ')}"
          raise ActiveRecord::RecordInvalid.new(product)
        end

        # Update categories
        assign_categories(product, categories)
        @processed_count += 1
      end
    rescue StandardError => e
      puts "Error processing row: #{e.message}"
      @skipped_rows << { row: row, reason: e.message }
    end
  end

  def build_product_attributes(row)
    material_id = find_material_id(row['Material'])
    puts "Found material_id: #{material_id.inspect} for material: #{row['Material']}"
    
    grade = row['Grado'] || row['Grado '] || row['Grado'.strip]
    material_grade_id = find_material_grade_id(row['Material'], grade, row['CODIGO'])
    puts "Found material_grade_id: #{material_grade_id.inspect} for grade: #{grade}"

    # Get thread type from the correct column name
    thread_type = row['Tipo de Rosca'] || row['Tipo de Rosca '] || row['Tipo de Rosca'.strip]
    puts "Thread type from CSV: #{thread_type.inspect}"
    thread_type_id = find_thread_type_id(thread_type)
    puts "Found thread_type_id: #{thread_type_id.inspect} for thread type: #{thread_type}"

    # Get point type from the correct column name (handling trailing space)
    point_type = row['Punta'] || row['Punta '] || row['Punta'.strip]
    puts "Point type from CSV: #{point_type.inspect}"

    {
      description: row['DESCRIPCION'],
      short_description: extract_short_description(row['DESCRIPCION']),
      measurement_system: extract_measurement_system(row['LINEA']),
      material_id: material_id,
      material_grade_id: material_grade_id,
      thread_type_id: thread_type_id,
      head_type_id: find_head_type_id(row['Cabeza']),
      point_type_id: find_point_type_id(point_type),
      finish_id: find_finish_id(row['Acabado']),
      drive_type_id: find_drive_type_id(row['Drive']),
      length: parse_length(row['Largo']),
      thread_length: parse_length(row['Largo de Rosca']),
      active: true
    }
  end

  def extract_measurement_system(linea)
    return :metric if linea.include?('METRIC')
    :inch
  end

  def find_material_id(material_name)
    return nil unless material_name.present?

    puts "\nProcessing material: #{material_name}"
    
    # Find material by name in the reference data
    material_data = find_material_in_reference_data(material_name)
    puts "Found material data: #{material_data.inspect}"
    return nil unless material_data

    # First try to find existing material by code
    existing_material = Material.find_by(code: material_data['code'])
    puts "Looking for existing material by code #{material_data['code']}: #{existing_material.inspect}"
    return existing_material.id if existing_material

    # If not found by code, try to find by name
    existing_material = Material.find_by(name: material_data['name']['en'])
    puts "Looking for existing material by name #{material_data['name']['en']}: #{existing_material.inspect}"
    return existing_material.id if existing_material

    # If still not found, create new material
    puts "Creating new material with name: #{material_data['name']['en']} and code: #{material_data['code']}"
    Material.create!(
      name: material_data['name']['en'],
      code: material_data['code']
    ).id
  end

  def find_material_in_reference_data(material_name)
    # Clean up the material name - remove parentheses and their contents
    clean_name = material_name.gsub(/\([^)]*\)/, '').strip.upcase
    puts "Cleaned material name: #{clean_name}"

    # Try to find exact match first
    material_data = @reference_data['materials'].find do |m|
      en_match = m['name']['en'].upcase == clean_name
      es_match = m['name']['es'].upcase == clean_name
      puts "Checking against: #{m['name']['en']} (#{en_match}) or #{m['name']['es']} (#{es_match})"
      en_match || es_match
    end
    puts "Found material data: #{material_data.inspect}"
    material_data
  end

  def find_material_grade_id(material_name, grade, sku)
    return nil if grade.blank?

    Rails.logger.info "\n=== Processing Material Grade ==="
    Rails.logger.info "Original grade: #{grade.inspect}"
    Rails.logger.info "Original material: #{material_name.inspect}"
    Rails.logger.info "SKU: #{sku}"

    # Clean up the grade name
    cleaned_grade = grade.gsub(/\([^)]*\)/, '').strip.upcase
    Rails.logger.info "Cleaned grade name: #{cleaned_grade.inspect}"

    # Clean up the material name - remove parentheses and their contents
    clean_material_name = material_name.gsub(/\([^)]*\)/, '').strip.upcase
    Rails.logger.info "Cleaned material name: #{clean_material_name.inspect}"

    # First find the material to get its code
    material_data = @reference_data['materials'].find do |m|
      en_match = m['name']['en'].upcase == clean_material_name
      es_match = m['name']['es'].upcase == clean_material_name
      Rails.logger.info "Checking material: #{m['name']['en']} (#{en_match}) or #{m['name']['es']} (#{es_match})"
      en_match || es_match
    end

    if material_data.nil?
      Rails.logger.info "Material not found in reference data, skipping grade lookup"
      return nil
    end

    material_code = material_data['code']
    Rails.logger.info "Found material code: #{material_code}"

    # Debug: Print all available grades for this material
    Rails.logger.info "\nAvailable grades for material #{material_code}:"
    @reference_data['material_grades'].each do |g|
      if g['material'] == material_code
        Rails.logger.info "- #{g['name']['en']} (#{g['name']['es']})"
      end
    end

    # Try to find the grade
    grade_data = @reference_data['material_grades'].find do |g|
      if g['material'] == material_code
        grade_match = g['name']['en'].upcase == cleaned_grade || g['name']['es'].upcase == cleaned_grade
        Rails.logger.info "Checking grade: #{g['name']['en']} (#{grade_match})"
        grade_match
      end
    end

    if grade_data
      Rails.logger.info "Found matching grade: #{grade_data['name']['en']}"
      material = Material.find_by(code: material_code)
      if material
        grade = MaterialGrade.find_or_create_by!(
          name: grade_data['name'][@language],
          material: material
        )
        Rails.logger.info "Created/found material grade: #{grade.name}"
        return grade.id
      end
    end

    Rails.logger.info "No matching grade found"
    nil
  end

  def find_thread_type_id(thread_type)
    puts "\nProcessing thread type: #{thread_type.inspect}"
    return nil if thread_type.blank?
    puts "Thread type is present, proceeding with processing"
    
    # Clean up the thread type name - remove parentheses and their contents
    clean_name = thread_type.gsub(/\([^)]*\)/, '').strip.upcase
    puts "Cleaned thread type name: #{clean_name.inspect}"
    
    # Find in reference data
    puts "Searching reference data for thread type..."
    @reference_data['thread_types'].each do |t|
      en_name = t['name']['en'].upcase
      es_name = t['name']['es'].upcase
      puts "Checking against reference data entry:"
      puts "  - English name: #{en_name}"
      puts "  - Spanish name: #{es_name}"
      puts "  - Looking for match in: #{clean_name}"
      
      # Check for exact match first
      if clean_name == en_name || clean_name == es_name
        puts "Found exact match for thread type in reference data: #{t.inspect}"
        existing_type = ThreadType.find_by(name: t['name']['en'])
        puts "Looking for existing thread type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing thread type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new thread type with name: #{t['name']['en']}"
          return ThreadType.create!(name: t['name']['en']).id
        end
      end
      
      # Then check for partial match
      if clean_name.include?(en_name) || clean_name.include?(es_name)
        puts "Found partial match for thread type in reference data: #{t.inspect}"
        existing_type = ThreadType.find_by(name: t['name']['en'])
        puts "Looking for existing thread type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing thread type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new thread type with name: #{t['name']['en']}"
          return ThreadType.create!(name: t['name']['en']).id
        end
      end
    end
    
    puts "No matching thread type found in reference data"
    nil
  end

  def find_head_type_id(head_type)
    puts "\nProcessing head type: #{head_type.inspect}"
    return nil if head_type.blank?
    puts "Head type is present, proceeding with processing"
    
    # Clean up the head type name - remove parentheses and their contents
    clean_name = head_type.gsub(/\([^)]*\)/, '').strip.upcase
    puts "Cleaned head type name: #{clean_name.inspect}"
    
    # Find in reference data
    puts "Searching reference data for head type..."
    @reference_data['head_types'].each do |t|
      en_name = t['name']['en'].upcase
      es_name = t['name']['es'].upcase
      puts "Checking against reference data entry:"
      puts "  - English name: #{en_name}"
      puts "  - Spanish name: #{es_name}"
      puts "  - Looking for match in: #{clean_name}"
      
      # First check for exact match in the specified language
      if @language == 'es' && clean_name == es_name
        puts "Found exact match in Spanish for head type in reference data: #{t.inspect}"
        existing_type = HeadType.find_by(name: t['name']['es'])
        puts "Looking for existing head type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing head type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new head type with name: #{t['name']['es']}"
          return HeadType.create!(name: t['name']['es']).id
        end
      elsif @language == 'en' && clean_name == en_name
        puts "Found exact match in English for head type in reference data: #{t.inspect}"
        existing_type = HeadType.find_by(name: t['name']['en'])
        puts "Looking for existing head type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing head type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new head type with name: #{t['name']['en']}"
          return HeadType.create!(name: t['name']['en']).id
        end
      end
      
      # If no match in specified language, check other language
      if clean_name == en_name || clean_name == es_name
        puts "Found exact match in other language for head type in reference data: #{t.inspect}"
        existing_type = HeadType.find_by(name: t['name']['en'])
        puts "Looking for existing head type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing head type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new head type with name: #{t['name']['en']}"
          return HeadType.create!(name: t['name']['en']).id
        end
      end
      
      # Then check for partial match in specified language
      if @language == 'es' && clean_name.include?(es_name)
        puts "Found partial match in Spanish for head type in reference data: #{t.inspect}"
        existing_type = HeadType.find_by(name: t['name']['es'])
        puts "Looking for existing head type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing head type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new head type with name: #{t['name']['es']}"
          return HeadType.create!(name: t['name']['es']).id
        end
      elsif @language == 'en' && clean_name.include?(en_name)
        puts "Found partial match in English for head type in reference data: #{t.inspect}"
        existing_type = HeadType.find_by(name: t['name']['en'])
        puts "Looking for existing head type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing head type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new head type with name: #{t['name']['en']}"
          return HeadType.create!(name: t['name']['en']).id
        end
      end
      
      # If no partial match in specified language, check other language
      if clean_name.include?(en_name) || clean_name.include?(es_name)
        puts "Found partial match in other language for head type in reference data: #{t.inspect}"
        existing_type = HeadType.find_by(name: t['name']['en'])
        puts "Looking for existing head type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing head type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new head type with name: #{t['name']['en']}"
          return HeadType.create!(name: t['name']['en']).id
        end
      end
    end
    
    puts "No matching head type found in reference data"
    nil
  end

  def find_point_type_id(point_type)
    puts "\nProcessing point type: #{point_type.inspect}"
    return nil if point_type.blank?
    puts "Point type is present, proceeding with processing"
    
    # Clean up the point type name - remove parentheses and their contents
    clean_name = point_type.gsub(/\([^)]*\)/, '').strip.upcase
    puts "Cleaned point type name: #{clean_name.inspect}"
    
    # Find in reference data
    puts "Searching reference data for point type..."
    puts "Current language setting: #{@language}"
    puts "Reference data point types: #{@reference_data['point_types'].inspect}"
    
    @reference_data['point_types'].each do |t|
      en_name = t['name']['en'].upcase
      es_name = t['name']['es'].upcase
      puts "\nChecking against reference data entry:"
      puts "  - English name: #{en_name}"
      puts "  - Spanish name: #{es_name}"
      puts "  - Looking for match in: #{clean_name}"
      puts "  - Original point type: #{point_type.upcase}"
      
      # First check for exact match in the specified language
      if @language == 'es' && (clean_name == es_name || point_type.upcase.include?(es_name))
        puts "Found exact match in Spanish for point type in reference data: #{t.inspect}"
        existing_type = PointType.find_by(name: t['name']['es'])
        puts "Looking for existing point type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing point type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new point type with name: #{t['name']['es']}"
          return PointType.create!(name: t['name']['es']).id
        end
      elsif @language == 'en' && (clean_name == en_name || point_type.upcase.include?(en_name))
        puts "Found exact match in English for point type in reference data: #{t.inspect}"
        existing_type = PointType.find_by(name: t['name']['en'])
        puts "Looking for existing point type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing point type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new point type with name: #{t['name']['en']}"
          return PointType.create!(name: t['name']['en']).id
        end
      end
      
      # If no match in specified language, check other language
      if clean_name == en_name || clean_name == es_name || point_type.upcase.include?(en_name) || point_type.upcase.include?(es_name)
        puts "Found match in other language for point type in reference data: #{t.inspect}"
        existing_type = PointType.find_by(name: t['name']['en'])
        puts "Looking for existing point type in database: #{existing_type.inspect}"
        
        if existing_type
          puts "Found existing point type with ID: #{existing_type.id}"
          return existing_type.id
        else
          puts "Creating new point type with name: #{t['name']['en']}"
          return PointType.create!(name: t['name']['en']).id
        end
      end
    end
    
    puts "No matching point type found in reference data"
    nil
  end

  def find_finish_id(finish)
    puts "\nProcessing finish: #{finish.inspect}"
    return nil if finish.blank?
    puts "Finish is present, proceeding with processing"
    
    # Clean up the finish name - remove parentheses and their contents
    clean_name = finish.gsub(/\([^)]*\)/, '').strip.upcase
    puts "Cleaned finish name: #{clean_name.inspect}"
    
    # Find in reference data
    puts "Searching reference data for finish..."
    puts "Current language setting: #{@language}"
    puts "Reference data finishes: #{@reference_data['finishes'].inspect}"
    
    @reference_data['finishes'].each do |f|
      en_name = f['name']['en'].upcase
      es_name = f['name']['es'].upcase
      puts "\nChecking against reference data entry:"
      puts "  - English name: #{en_name}"
      puts "  - Spanish name: #{es_name}"
      puts "  - Looking for match in: #{clean_name}"
      puts "  - Original finish: #{finish.upcase}"
      
      # First check for exact match in the specified language
      if @language == 'es' && (clean_name == es_name || finish.upcase.include?(es_name))
        puts "Found exact match in Spanish for finish in reference data: #{f.inspect}"
        existing_finish = Finish.find_by(name: f['name']['es'])
        puts "Looking for existing finish in database: #{existing_finish.inspect}"
        
        if existing_finish
          puts "Found existing finish with ID: #{existing_finish.id}"
          return existing_finish.id
        else
          puts "Creating new finish with name: #{f['name']['es']} and code: #{f['code']}"
          return Finish.create!(name: f['name']['es'], code: f['code']).id
        end
      elsif @language == 'en' && (clean_name == en_name || finish.upcase.include?(en_name))
        puts "Found exact match in English for finish in reference data: #{f.inspect}"
        existing_finish = Finish.find_by(name: f['name']['en'])
        puts "Looking for existing finish in database: #{existing_finish.inspect}"
        
        if existing_finish
          puts "Found existing finish with ID: #{existing_finish.id}"
          return existing_finish.id
        else
          puts "Creating new finish with name: #{f['name']['en']} and code: #{f['code']}"
          return Finish.create!(name: f['name']['en'], code: f['code']).id
        end
      end
      
      # If no match in specified language, check other language
      if clean_name == en_name || clean_name == es_name || finish.upcase.include?(en_name) || finish.upcase.include?(es_name)
        puts "Found match in other language for finish in reference data: #{f.inspect}"
        existing_finish = Finish.find_by(name: f['name']['en'])
        puts "Looking for existing finish in database: #{existing_finish.inspect}"
        
        if existing_finish
          puts "Found existing finish with ID: #{existing_finish.id}"
          return existing_finish.id
        else
          puts "Creating new finish with name: #{f['name']['en']} and code: #{f['code']}"
          return Finish.create!(name: f['name']['en'], code: f['code']).id
        end
      end
    end
    
    puts "No matching finish found in reference data"
    nil
  end

  def find_drive_type_id(drive_type)
    return nil if drive_type.blank?

    Rails.logger.info "Processing drive type: #{drive_type}"
    cleaned_name = drive_type.gsub(/\([^)]*\)/, '').strip.upcase
    Rails.logger.info "Cleaned drive type name: #{cleaned_name}"

    # Search through reference data
    reference_data = @reference_data['drive_types']
    Rails.logger.info "Checking against #{reference_data.size} reference drive types"

    # First try exact match in specified language
    if @language
      reference_data.each do |type|
        if type['name'][@language].upcase == cleaned_name
          Rails.logger.info "Found exact match in #{@language}: #{type['name'][@language]}"
          return DriveType.find_or_create_by(name: type['name'][@language]).id
        end
      end
    end

    # Then try exact match in other language
    other_lang = @language == 'en' ? 'es' : 'en'
    reference_data.each do |type|
      if type['name'][other_lang].upcase == cleaned_name
        Rails.logger.info "Found exact match in #{other_lang}: #{type['name'][other_lang]}"
        return DriveType.find_or_create_by(name: type['name'][other_lang]).id
      end
    end

    # Then try partial match in specified language
    if @language
      reference_data.each do |type|
        if cleaned_name.include?(type['name'][@language].upcase)
          Rails.logger.info "Found partial match in #{@language}: #{type['name'][@language]}"
          return DriveType.find_or_create_by(name: type['name'][@language]).id
        end
      end
    end

    # Finally try partial match in other language
    reference_data.each do |type|
      if cleaned_name.include?(type['name'][other_lang].upcase)
        Rails.logger.info "Found partial match in #{other_lang}: #{type['name'][other_lang]}"
        return DriveType.find_or_create_by(name: type['name'][other_lang]).id
      end
    end

    # If no match found, create new drive type in specified language
    if @language
      Rails.logger.info "No match found, creating new drive type: #{cleaned_name}"
      return DriveType.find_or_create_by(name: cleaned_name).id
    end

    Rails.logger.info "No match found and no language specified, skipping drive type"
    nil
  end

  def extract_categories(row)
    {
      category: find_matching_category(row['Categoria'])
    }
  end

  def find_matching_category(csv_category)
    return nil if csv_category.blank?

    Rails.logger.info "\n=== Processing Category ==="
    Rails.logger.info "Original category: #{csv_category.inspect}"

    # Clean up the category name - remove parentheses and their contents
    clean_category = csv_category.gsub(/\([^)]*\)/, '').strip.upcase
    Rails.logger.info "Cleaned category: #{clean_category.inspect}"

    # First try to find an exact match in the lowest level categories
    Rails.logger.info "Searching for exact match in children categories..."
    matching_category = find_exact_match_in_children(clean_category)
    if matching_category
      Rails.logger.info "Found exact match in children: #{matching_category.name}"
      return matching_category
    end

    # If no exact match, try to find a parent category that contains the CSV category
    Rails.logger.info "No exact match found, searching in parent categories..."
    matching_category = find_parent_category_containing(clean_category)
    if matching_category
      Rails.logger.info "Found matching parent category: #{matching_category.name}"
      return matching_category
    end

    Rails.logger.info "No matching category found for: #{clean_category}"
    nil
  end

  def find_exact_match_in_children(clean_category)
    Rails.logger.info "Checking children categories..."
    @reference_data['categories'].each do |parent|
      next unless parent['children']
      
      Rails.logger.info "Checking parent: #{parent['name'][@language]}"
      parent['children'].each do |child|
        child_name_en = child['name']['en'].upcase
        child_name_es = child['name']['es'].upcase
        
        Rails.logger.info "  Checking child: #{child['name'][@language]}"
        Rails.logger.info "  Comparing with: #{clean_category}"
        Rails.logger.info "  Child EN: #{child_name_en}"
        Rails.logger.info "  Child ES: #{child_name_es}"
        
        if child_name_en == clean_category || child_name_es == clean_category
          Rails.logger.info "  Found exact match!"
          return find_or_create_category(child['name'][@language])
        end
      end
    end
    nil
  end

  def find_parent_category_containing(clean_category)
    Rails.logger.info "Checking parent categories..."
    @reference_data['categories'].each do |parent|
      parent_name_en = parent['name']['en'].upcase
      parent_name_es = parent['name']['es'].upcase
      
      Rails.logger.info "Checking parent: #{parent['name'][@language]}"
      Rails.logger.info "Parent EN: #{parent_name_en}"
      Rails.logger.info "Parent ES: #{parent_name_es}"
      
      # Check if the CSV category contains the parent name or vice versa
      if clean_category.include?(parent_name_en) || 
         clean_category.include?(parent_name_es) ||
         parent_name_en.include?(clean_category) ||
         parent_name_es.include?(clean_category)
        
        Rails.logger.info "Found matching parent category!"
        return find_or_create_category(parent['name'][@language])
      end
    end
    nil
  end

  def find_or_create_category(name, parent = nil)
    return nil unless name.present?

    # First try to find the category
    category = Category.find_by(name: name)
    return category if category

    # If not found, create it
    Category.create!(
      name: name,
      parent: parent,
      is_visible: true,
      display_order: 0
    )
  end

  def assign_categories(product, categories)
    # Clear existing categories
    product.product_categories.destroy_all

    # Start with the main category and traverse down
    current_category = nil
    
    # First try to find the deepest matching category
    if categories[:family].present?
      current_category = find_deepest_category(categories[:family])
    elsif categories[:sub_category].present?
      current_category = find_deepest_category(categories[:sub_category])
    elsif categories[:main_category].present?
      current_category = find_deepest_category(categories[:main_category])
    end

    return unless current_category

    # Create the category if it doesn't exist
    category = find_or_create_category(current_category['name'][@language])
    return unless category

    ProductCategory.create!(product: product, category: category)
  end

  def find_deepest_category(name)
    return nil unless name.present?

    @reference_data['categories'].each do |category|
      # Check if this is the category we're looking for
      if category['name'][@language].upcase == name.upcase
        return category
      end

      # Check children recursively
      if category['children']
        category['children'].each do |child|
          if child['name'][@language].upcase == name.upcase
            return child
          end
        end
      end
    end
    nil
  end

  def extract_short_description(description)
    return nil unless description.present?
    
    if description.include?('*')
      description.split('*').last.strip
    else
      description
    end
  end

  def parse_length(length_str)
    return nil unless length_str.present?
    
    length_str = length_str.strip.gsub('"', '')
    
    if length_str.include?('-')
      # Handle imperial format like 1-1/4
      parts = length_str.split('-')
      if parts.length == 2 && parts[1].include?('/')
        fraction_parts = parts[1].split('/')
        if fraction_parts.length == 2
          whole = parts[0].to_f
          fraction = fraction_parts[0].to_f / fraction_parts[1].to_f
          whole + fraction
        else
          length_str.to_f
        end
      else
        length_str.to_f
      end
    else
      length_str.to_f
    end
  end

  def extract_material_name(linea)
    return nil unless linea.present?

    puts "Extracting material from LINEA: #{linea}"
    
    # Extract material name from LINEA column
    # Example: "18-8 SS INCH FASTENER" -> "STAINLESS STEEL"
    result = if linea.include?('SS')
      puts "Found SS in LINEA"
      'STAINLESS STEEL'
    elsif linea.include?('STEEL') && !linea.include?('SS')
      puts "Found STEEL (not SS) in LINEA"
      'CARBON STEEL'
    elsif linea.include?('BRASS')
      puts "Found BRASS in LINEA"
      'BRASS'
    elsif linea.include?('BRONZE')
      puts "Found BRONZE in LINEA"
      'SILICON BRONZE'
    elsif linea.include?('ALUMINUM')
      puts "Found ALUMINUM in LINEA"
      'ALUMINUM'
    elsif linea.include?('MONEL')
      puts "Found MONEL in LINEA"
      'MONEL'
    end
    
    puts "Extracted material name: #{result.inspect}"
    result
  end

  def load_reference_data
    YAML.load_file(Rails.root.join('config', 'reference_data.yml'))
  end

  def generate_error_report
    return if @skipped_rows.empty?

    error_file = Rails.root.join('tmp', "import_errors_#{Time.current.strftime('%Y%m%d_%H%M%S')}.csv")
    
    CSV.open(error_file, 'w') do |csv|
      csv << ['SKU', 'Description', 'Reason']
      @skipped_rows.each do |row_data|
        csv << [
          row_data[:row]['CODIGO'],
          row_data[:row]['DESCRIPCION'],
          row_data[:reason]
        ]
      end
    end

    puts "\nError report generated at: #{error_file}"
  end

  def generate_summary
    puts "\nImport Summary:"
    puts "Processed: #{@processed_count} products"
    puts "Skipped: #{@skipped_rows.size} products"
    puts "Errors: #{@errors.size} errors"
  end
end 