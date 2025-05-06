namespace :reference_data do
  desc "Populate reference data from YAML file based on language setting"
  task populate: :environment do
    require 'yaml'
    
    # Get language setting from ENV or default to 'en'
    language = ENV['LANGUAGE'] || 'en'
    puts "Populating reference data for language: #{language}"
    
    # Load reference data from YAML
    reference_data = YAML.load_file(Rails.root.join('config', 'reference_data.yml'))
    
    # Process materials
    if reference_data['materials']
      puts "\nProcessing materials..."
      reference_data['materials'].each do |material|
        existing = Material.find_by(code: material['code'])
        if existing
          existing.update!(name: material['name'][language])
          print "u" # updated
        else
          Material.create!(
            name: material['name'][language],
            code: material['code']
          )
          print "."
        end
      end
      puts "\nMaterials processed!"
    end
    
    # Process material grades
    if reference_data['material_grades']
      puts "\nProcessing material grades..."
      reference_data['material_grades'].each do |grade|
        material = Material.find_by(code: grade['material'])
        next unless material
        existing = MaterialGrade.find_by(name: grade['name'][language], material_id: material.id)
        if existing
          print "u" # updated
        else
          MaterialGrade.create!(
            name: grade['name'][language],
            material: material
          )
          print "."
        end
      end
      puts "\nMaterial grades processed!"
    end
    
    # Process thread types
    if reference_data['thread_types']
      puts "\nProcessing thread types..."
      reference_data['thread_types'].each do |thread_type|
        existing = ThreadType.find_by(name: thread_type['name'][language])
        if existing
          print "u" # updated
        else
          ThreadType.create!(
            name: thread_type['name'][language]
          )
          print "."
        end
      end
      puts "\nThread types processed!"
    end
    
    # Process head types
    if reference_data['head_types']
      puts "\nProcessing head types..."
      reference_data['head_types'].each do |head_type|
        existing = HeadType.find_by(name: head_type['name'][language])
        if existing
          print "u" # updated
        else
          HeadType.create!(
            name: head_type['name'][language]
          )
          print "."
        end
      end
      puts "\nHead types processed!"
    end
    
    # Process point types
    if reference_data['point_types']
      puts "\nProcessing point types..."
      reference_data['point_types'].each do |point_type|
        existing = PointType.find_by(name: point_type['name'][language])
        if existing
          print "u" # updated
        else
          PointType.create!(
            name: point_type['name'][language]
          )
          print "."
        end
      end
      puts "\nPoint types processed!"
    end
    
    # Process finishes
    if reference_data['finishes']
      puts "\nProcessing finishes..."
      reference_data['finishes'].each do |finish|
        existing = Finish.find_by(code: finish['code'])
        if existing
          existing.update!(name: finish['name'][language])
          print "u" # updated
        else
          Finish.create!(
            name: finish['name'][language],
            code: finish['code']
          )
          print "."
        end
      end
      puts "\nFinishes processed!"
    end
    
    # Process drive types
    if reference_data['drive_types']
      puts "\nProcessing drive types..."
      reference_data['drive_types'].each do |drive_type|
        existing = DriveType.find_by(name: drive_type['name'][language])
        if existing
          print "u" # updated
        else
          DriveType.create!(
            name: drive_type['name'][language]
          )
          print "."
        end
      end
      puts "\nDrive types processed!"
    end
    
    # Process categories (hierarchical)
    if reference_data['categories']
      puts "\nProcessing categories..."
      process_categories(reference_data['categories'], nil, language)
      puts "\nCategories processed!"
    end
    
    puts "\nReference data population completed!"
  end
  
  private
  
  def process_categories(categories, parent_id, language)
    categories.each do |category_data|
      # Create or find the category
      category = Category.find_or_create_by!(
        name: category_data['name'][language],
        parent_id: parent_id
      )
      print "."
      
      # Process subcategories if they exist
      if category_data['children']
        process_categories(category_data['children'], category.id, language)
      end
    end
  end
end 