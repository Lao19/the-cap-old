# db/seeds.rb

# Clear existing data
Product.destroy_all
Category.destroy_all
Material.destroy_all
MaterialGrade.destroy_all
ThreadType.destroy_all
HeadType.destroy_all
PointType.destroy_all
DriveType.destroy_all
Finish.destroy_all

puts "Creating base data..."

# Create Materials
materials = [
  { name: "Stainless Steel", code: "SS" },
  { name: "Carbon Steel", code: "CS" },
  { name: "Brass", code: "BR" },
  { name: "Silicon Bronze", code: "SB" },
  { name: "Aluminum", code: "AL" }
]

materials.each do |attrs|
  Material.create!(attrs)
end

# Create Material Grades
material_grades = [
  { name: "18-8", material: Material.find_by(code: "SS") },
  { name: "316", material: Material.find_by(code: "SS") },
  { name: "304", material: Material.find_by(code: "SS") },
  { name: "A2", material: Material.find_by(code: "SS") },
  { name: "A4", material: Material.find_by(code: "SS") },
  { name: "Grade 2", material: Material.find_by(code: "CS") },
  { name: "Grade 5", material: Material.find_by(code: "CS") },
  { name: "Grade 8", material: Material.find_by(code: "CS") },
  { name: "Class 8.8", material: Material.find_by(code: "CS") },
  { name: "Class 10.9", material: Material.find_by(code: "CS") },
  { name: "C36000", material: Material.find_by(code: "BR") },
  { name: "C26000", material: Material.find_by(code: "BR") },
  { name: "C65500", material: Material.find_by(code: "SB") },
  { name: "6061-T6", material: Material.find_by(code: "AL") }
]

material_grades.each do |attrs|
  MaterialGrade.create!(attrs)
end

# Create Thread Types
thread_types = [
  { name: "FULL THREAD" },
  { name: "PARTIAL THREAD" },
  { name: "UNC" },
  { name: "UNF" },
  { name: "METRIC COARSE" },
  { name: "METRIC FINE" }
]

thread_types.each do |attrs|
  ThreadType.create!(attrs)
end

# Create Head Types
head_types = [
  { name: "HEX HEAD" },
  { name: "SOCKET HEAD" },
  { name: "BUTTON HEAD" },
  { name: "FLAT HEAD" },
  { name: "ROUND HEAD" },
  { name: "PAN HEAD" },
  { name: "TRUSS HEAD" },
  { name: "OVAL HEAD" }
]

head_types.each do |attrs|
  HeadType.create!(attrs)
end

# Create Point Types
point_types = [
  { name: "STANDARD POINT" },
  { name: "BLUNT POINT" },
  { name: "DOG POINT" },
  { name: "CONE POINT" },
  { name: "CUP POINT" },
  { name: "OVAL POINT" }
]

point_types.each do |attrs|
  PointType.create!(attrs)
end

# Create Finishes
finishes = [
  { name: "PLAIN", code: "PL" },
  { name: "ZINC PLATED", code: "ZN" },
  { name: "HOT DIP GALVANIZED", code: "HDG" },
  { name: "BLACK OXIDE", code: "BO" },
  { name: "CHROME", code: "CR" },
  { name: "NICKEL", code: "NI" }
]

finishes.each do |attrs|
  Finish.create!(attrs)
end

# Create Drive Types
drive_types = [
  { name: "HEX SOCKET" },
  { name: "PHILLIPS" },
  { name: "SLOTTED" },
  { name: "TORX" },
  { name: "SQUARE" },
  { name: "COMBINATION" },
  { name: "SNAKE EYES" }
]

drive_types.each do |attrs|
  DriveType.create!(attrs)
end

puts "Creating categories..."

# Level 1: Measurement Systems
inch = Category.create!(name: "Imperial (Inch)", display_order: 10, meta_title: "Imperial Fasteners", meta_description: "Browse our selection of inch-based fastener products")
metric = Category.create!(name: "Metric", display_order: 20, meta_title: "Metric Fasteners", meta_description: "Browse our selection of metric-based fastener products")

# Level 2: Product Families
inch_hex = Category.create!(name: "Hexagon Head Cap Screws", parent: inch, display_order: 10, meta_title: "Imperial Hex Cap Screws", meta_description: "Hexagon head cap screws in imperial sizes")
inch_socket = Category.create!(name: "Socket Head Cap Screws", parent: inch, display_order: 20, meta_title: "Imperial Socket Cap Screws", meta_description: "Socket head cap screws in imperial sizes")
inch_machine = Category.create!(name: "Machine Screws", parent: inch, display_order: 30, meta_title: "Imperial Machine Screws", meta_description: "Machine screws in imperial sizes")
inch_self_tap = Category.create!(name: "Self-Tapping Screws", parent: inch, display_order: 40, meta_title: "Imperial Self-Tapping Screws", meta_description: "Self-tapping screws in imperial sizes")

metric_hex = Category.create!(name: "Hexagon Head Cap Screws", parent: metric, display_order: 10, meta_title: "Metric Hex Cap Screws", meta_description: "Hexagon head cap screws in metric sizes")
metric_socket = Category.create!(name: "Socket Head Cap Screws", parent: metric, display_order: 20, meta_title: "Metric Socket Cap Screws", meta_description: "Socket head cap screws in metric sizes")
metric_machine = Category.create!(name: "Machine Screws", parent: metric, display_order: 30, meta_title: "Metric Machine Screws", meta_description: "Machine screws in metric sizes")
metric_self_tap = Category.create!(name: "Self-Tapping Screws", parent: metric, display_order: 40, meta_title: "Metric Self-Tapping Screws", meta_description: "Self-tapping screws in metric sizes")

# Level 3: Materials
inch_hex_18_8 = Category.create!(name: "18-8 Stainless Steel", parent: inch_hex, display_order: 10)
inch_hex_316 = Category.create!(name: "316 Stainless Steel", parent: inch_hex, display_order: 20)
inch_hex_zinc = Category.create!(name: "Zinc Plated Steel", parent: inch_hex, display_order: 30)
inch_hex_plain = Category.create!(name: "Plain Steel", parent: inch_hex, display_order: 40)

metric_hex_a2 = Category.create!(name: "A2 Stainless Steel", parent: metric_hex, display_order: 10)
metric_hex_a4 = Category.create!(name: "A4 Stainless Steel", parent: metric_hex, display_order: 20)
metric_hex_zinc = Category.create!(name: "Zinc Plated Steel", parent: metric_hex, display_order: 30)
metric_hex_plain = Category.create!(name: "Plain Steel", parent: metric_hex, display_order: 40)

# Level 4: Thread Types
inch_hex_18_8_full = Category.create!(name: "Full Thread", parent: inch_hex_18_8, display_order: 10)
inch_hex_18_8_partial = Category.create!(name: "Partial Thread", parent: inch_hex_18_8, display_order: 20)

inch_hex_316_full = Category.create!(name: "Full Thread", parent: inch_hex_316, display_order: 10)
inch_hex_316_partial = Category.create!(name: "Partial Thread", parent: inch_hex_316, display_order: 20)

metric_hex_a2_full = Category.create!(name: "Full Thread", parent: metric_hex_a2, display_order: 10)
metric_hex_a2_partial = Category.create!(name: "Partial Thread", parent: metric_hex_a2, display_order: 20)

metric_hex_a4_full = Category.create!(name: "Full Thread", parent: metric_hex_a4, display_order: 10)
metric_hex_a4_partial = Category.create!(name: "Partial Thread", parent: metric_hex_a4, display_order: 20)

puts "Creating products..."

# Sample products data
products_data = [
  # 18-8 SS Hex Head Cap Screws (Inch) - Full Thread
  { 
    sku: "3018-100038", 
    description: "18-8 SS HEX HEAD CAP SCREW FULL THREAD UNC * 3/8-16 X 1-1/2",
    short_description: "18-8 Hex Cap Screw 3/8-16 x 1-1/2",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "18-8"),
    thread_type: ThreadType.find_by(name: "FULL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 1.5,
    thread_length: 1.5,
    measurement_system: :inch,
    categories: [inch_hex_18_8_full]
  },
  {
    sku: "3018-100044",
    description: "18-8 SS HEX HEAD CAP SCREW FULL THREAD UNC * 3/8-16 X 1-3/4",
    short_description: "18-8 Hex Cap Screw 3/8-16 x 1-3/4",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "18-8"),
    thread_type: ThreadType.find_by(name: "FULL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 1.75,
    thread_length: 1.75,
    measurement_system: :inch,
    categories: [inch_hex_18_8_full]
  },
  {
    sku: "3018-100051",
    description: "18-8 SS HEX HEAD CAP SCREW FULL THREAD UNC * 3/8-16 X 2\"",
    short_description: "18-8 Hex Cap Screw 3/8-16 x 2\"",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "18-8"),
    thread_type: ThreadType.find_by(name: "FULL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 2.0,
    thread_length: 2.0,
    measurement_system: :inch,
    categories: [inch_hex_18_8_full]
  },
  
  # 18-8 SS Hex Head Cap Screws (Inch) - Partial Thread
  {
    sku: "3018-100250",
    description: "18-8 SS HEX HEAD CAP SCREW PARTIAL THREAD UNC * 3/8-16 X 3\"",
    short_description: "18-8 Hex Cap Screw 3/8-16 x 3\"",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "18-8"),
    thread_type: ThreadType.find_by(name: "PARTIAL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 3.0,
    thread_length: 1.5,
    measurement_system: :inch,
    categories: [inch_hex_18_8_partial]
  },
  {
    sku: "3018-100251",
    description: "18-8 SS HEX HEAD CAP SCREW PARTIAL THREAD UNC * 3/8-16 X 3-1/2\"",
    short_description: "18-8 Hex Cap Screw 3/8-16 x 3-1/2\"",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "18-8"),
    thread_type: ThreadType.find_by(name: "PARTIAL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 3.5,
    thread_length: 1.5,
    measurement_system: :inch,
    categories: [inch_hex_18_8_partial]
  },
  
  # 316 SS Hex Head Cap Screws (Inch) - Full Thread
  {
    sku: "3700-060070",
    description: "316 SS HEX HEAD CAP SCREW FULL THREAD UNC * 1/4-20 X 1-1/2\"",
    short_description: "316 SS Hex Cap Screw 1/4-20 x 1-1/2\"",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "316"),
    thread_type: ThreadType.find_by(name: "FULL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 1.5,
    thread_length: 1.5,
    measurement_system: :inch,
    categories: [inch_hex_316_full]
  },
  {
    sku: "3700-060076",
    description: "316 SS HEX HEAD CAP SCREW FULL THREAD UNC * 1/4-20 X 1-3/4\"",
    short_description: "316 SS Hex Cap Screw 1/4-20 x 1-3/4\"",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "316"),
    thread_type: ThreadType.find_by(name: "FULL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 1.75,
    thread_length: 1.75,
    measurement_system: :inch,
    categories: [inch_hex_316_full]
  },
  
  # 316 SS Hex Head Cap Screws (Inch) - Partial Thread
  {
    sku: "3700-060089",
    description: "316 SS HEX HEAD CAP SCREW PARTIAL THREAD UNC * 1/4-20 X 3-1/2\"",
    short_description: "316 SS Hex Cap Screw 1/4-20 x 3-1/2\"",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "316"),
    thread_type: ThreadType.find_by(name: "PARTIAL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 3.5,
    thread_length: 1.25,
    measurement_system: :inch,
    categories: [inch_hex_316_partial]
  },
  {
    sku: "3700-060102",
    description: "316 SS HEX HEAD CAP SCREW PARTIAL THREAD UNC * 1/4-20 X 4\"",
    short_description: "316 SS Hex Cap Screw 1/4-20 x 4\"",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "316"),
    thread_type: ThreadType.find_by(name: "PARTIAL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 4.0,
    thread_length: 1.25,
    measurement_system: :inch,
    categories: [inch_hex_316_partial]
  },
  
  # A2 SS Hex Head Cap Screws (Metric) - Full Thread
  {
    sku: "4500-080025",
    description: "A2 SS DIN 933 HEX HEAD CAP SCREW FULL THREAD * M8-1.25 X 25",
    short_description: "A2 SS Hex Cap Screw M8-1.25 x 25mm",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "A2"),
    thread_type: ThreadType.find_by(name: "FULL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 25.0,
    thread_length: 25.0,
    measurement_system: :metric,
    categories: [metric_hex_a2_full]
  },
  {
    sku: "4500-080030",
    description: "A2 SS DIN 933 HEX HEAD CAP SCREW FULL THREAD * M8-1.25 X 30",
    short_description: "A2 SS Hex Cap Screw M8-1.25 x 30mm",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "A2"),
    thread_type: ThreadType.find_by(name: "FULL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 30.0,
    thread_length: 30.0,
    measurement_system: :metric,
    categories: [metric_hex_a2_full]
  },
  
  # A2 SS Hex Head Cap Screws (Metric) - Partial Thread
  {
    sku: "4511-080070",
    description: "A2 SS DIN 931 HEX HEAD CAP SCREW PARTIAL THREAD * M8-1.25 X 70",
    short_description: "A2 SS Hex Cap Screw M8-1.25 x 70mm",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "A2"),
    thread_type: ThreadType.find_by(name: "PARTIAL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 70.0,
    thread_length: 22.0,
    measurement_system: :metric,
    categories: [metric_hex_a2_partial]
  },
  {
    sku: "4511-080080",
    description: "A2 SS DIN 931 HEX HEAD CAP SCREW PARTIAL THREAD * M8-1.25 X 80",
    short_description: "A2 SS Hex Cap Screw M8-1.25 x 80mm",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "A2"),
    thread_type: ThreadType.find_by(name: "PARTIAL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 80.0,
    thread_length: 22.0,
    measurement_system: :metric,
    categories: [metric_hex_a2_partial]
  },
  
  # A4 SS Hex Head Cap Screws (Metric) - Full Thread
  {
    sku: "4700-100030",
    description: "A4 SS DIN 933 HEX HEAD CAP SCREW FULL THREAD * M10-1.5 X 30",
    short_description: "A4 SS Hex Cap Screw M10-1.5 x 30mm",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "A4"),
    thread_type: ThreadType.find_by(name: "FULL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 30.0,
    thread_length: 30.0,
    measurement_system: :metric,
    categories: [metric_hex_a4_full]
  },
  {
    sku: "4700-100035",
    description: "A4 SS DIN 933 HEX HEAD CAP SCREW FULL THREAD * M10-1.5 X 35",
    short_description: "A4 SS Hex Cap Screw M10-1.5 x 35mm",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "A4"),
    thread_type: ThreadType.find_by(name: "FULL THREAD"),
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: 35.0,
    thread_length: 35.0,
    measurement_system: :metric,
    categories: [metric_hex_a4_full]
  }
]

# Generate additional products to reach at least 100
# Define arrays for common attributes to randomize
inch_sizes = ["1/4-20", "5/16-18", "3/8-16", "1/2-13", "5/8-11", "3/4-10"]
inch_lengths = [0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5, 5.0, 6.0]
metric_sizes = ["M4-0.7", "M5-0.8", "M6-1.0", "M8-1.25", "M10-1.5", "M12-1.75", "M16-2.0", "M20-2.5"]
metric_lengths = [10, 12, 16, 20, 25, 30, 35, 40, 45, 50, 60, 70, 80, 90, 100, 120]

# Generate additional products to reach 100 total
additional_products = []

# Add 18-8 imperial hex head screws (different sizes)
10.times do |i|
  size = inch_sizes.sample
  length = inch_lengths.sample
  thread_type = [ThreadType.find_by(name: "FULL THREAD"), ThreadType.find_by(name: "PARTIAL THREAD")].sample
  
  # Generate appropriate SKU
  sku = "3018-#{rand(100000..999999)}"
  
  # Calculate thread length based on thread type and length
  thread_length = thread_type.name == "FULL THREAD" ? length : [length * 0.4, 2.0].min.round(2)
  
  # Determine appropriate category
  category = thread_type.name == "FULL THREAD" ? inch_hex_18_8_full : inch_hex_18_8_partial
  
  additional_products << {
    sku: sku,
    description: "18-8 SS HEX HEAD CAP SCREW #{thread_type.name} UNC * #{size} X #{length}\"",
    short_description: "18-8 Hex Cap Screw #{size} x #{length}\"",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "18-8"),
    thread_type: thread_type,
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: length,
    thread_length: thread_length,
    measurement_system: :inch,
    categories: [category]
  }
end

# Add 316 imperial hex head screws (different sizes)
10.times do |i|
  size = inch_sizes.sample
  length = inch_lengths.sample
  thread_type = [ThreadType.find_by(name: "FULL THREAD"), ThreadType.find_by(name: "PARTIAL THREAD")].sample
  
  # Generate appropriate SKU
  sku = "3700-#{rand(100000..999999)}"
  
  # Calculate thread length based on thread type and length
  thread_length = thread_type.name == "FULL THREAD" ? length : [length * 0.4, 2.0].min.round(2)
  
  # Determine appropriate category
  category = thread_type.name == "FULL THREAD" ? inch_hex_316_full : inch_hex_316_partial
  
  additional_products << {
    sku: sku,
    description: "316 SS HEX HEAD CAP SCREW #{thread_type.name} UNC * #{size} X #{length}\"",
    short_description: "316 SS Hex Cap Screw #{size} x #{length}\"",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "316"),
    thread_type: thread_type,
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: length,
    thread_length: thread_length,
    measurement_system: :inch,
    categories: [category]
  }
end

# Add A2 metric hex head screws (different sizes)
10.times do |i|
  size = metric_sizes.sample
  length = metric_lengths.sample
  thread_type = [ThreadType.find_by(name: "FULL THREAD"), ThreadType.find_by(name: "PARTIAL THREAD")].sample
  
  # Generate appropriate SKU
  prefix = thread_type.name == "FULL THREAD" ? "4500" : "4511"
  size_code = size.split("-")[0][1..-1].rjust(3, '0')
  length_code = length.to_s.rjust(3, '0')
  sku = "#{prefix}-#{size_code}#{length_code}"
  
  # Calculate thread length based on thread type and length
  thread_length = thread_type.name == "FULL THREAD" ? length : [length * 0.4, 30].min.round(0)
  
  # Determine appropriate category
  category = thread_type.name == "FULL THREAD" ? metric_hex_a2_full : metric_hex_a2_partial
  
  additional_products << {
    sku: sku,
    description: "A2 SS DIN #{thread_type.name == 'FULL THREAD' ? '933' : '931'} HEX HEAD CAP SCREW #{thread_type.name} * #{size} X #{length}",
    short_description: "A2 SS Hex Cap Screw #{size} x #{length}mm",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "A2"),
    thread_type: thread_type,
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: length,
    thread_length: thread_length,
    measurement_system: :metric,
    categories: [category]
  }
end

# Add A4 metric hex head screws (different sizes)
10.times do |i|
  size = metric_sizes.sample
  length = metric_lengths.sample
  thread_type = [ThreadType.find_by(name: "FULL THREAD"), ThreadType.find_by(name: "PARTIAL THREAD")].sample
  
  # Generate appropriate SKU
  prefix = thread_type.name == "FULL THREAD" ? "4700" : "4711"
  size_code = size.split("-")[0][1..-1].rjust(3, '0')
  length_code = length.to_s.rjust(3, '0')
  sku = "#{prefix}-#{size_code}#{length_code}"
  
  # Calculate thread length based on thread type and length
  thread_length = thread_type.name == "FULL THREAD" ? length : [length * 0.4, 30].min.round(0)
  
  # Determine appropriate category
  category = thread_type.name == "FULL THREAD" ? metric_hex_a4_full : metric_hex_a4_partial
  
  additional_products << {
    sku: sku,
    description: "A4 SS DIN #{thread_type.name == 'FULL THREAD' ? '933' : '931'} HEX HEAD CAP SCREW #{thread_type.name} * #{size} X #{length}",
    short_description: "A4 SS Hex Cap Screw #{size} x #{length}mm",
    material: Material.find_by(code: "SS"),
    material_grade: MaterialGrade.find_by(name: "A4"),
    thread_type: thread_type,
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: length,
    thread_length: thread_length,
    measurement_system: :metric,
    categories: [category]
  }
end

# Add zinc plated hex head screws - imperial
10.times do |i|
  size = inch_sizes.sample
  length = inch_lengths.sample
  thread_type = [ThreadType.find_by(name: "FULL THREAD"), ThreadType.find_by(name: "PARTIAL THREAD")].sample
  
  # Generate appropriate SKU
  sku = "7018-#{rand(100000..999999)}"
  
  # Calculate thread length based on thread type and length
  thread_length = thread_type.name == "FULL THREAD" ? length : [length * 0.4, 2.0].min.round(2)
  
  additional_products << {
    sku: sku,
    description: "ZINC PLATED HEX HEAD CAP SCREW #{thread_type.name} UNC * #{size} X #{length}\"",
    short_description: "Zinc Plated Hex Cap Screw #{size} x #{length}\"",
    material: Material.find_by(code: "CS"),
    material_grade: MaterialGrade.find_by(name: "Grade 5"),
    thread_type: thread_type,
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "ZN"),
    length: length,
    thread_length: thread_length,
    measurement_system: :inch,
    categories: [inch_hex_zinc]
  }
end

# Add zinc plated hex head screws - metric
10.times do |i|
  size = metric_sizes.sample
  length = metric_lengths.sample
  thread_type = [ThreadType.find_by(name: "FULL THREAD"), ThreadType.find_by(name: "PARTIAL THREAD")].sample
  
  # Generate appropriate SKU
  prefix = thread_type.name == "FULL THREAD" ? "7500" : "7511"
  size_code = size.split("-")[0][1..-1].rjust(3, '0')
  length_code = length.to_s.rjust(3, '0')
  sku = "#{prefix}-#{size_code}#{length_code}"
  
  # Calculate thread length based on thread type and length
  thread_length = thread_type.name == "FULL THREAD" ? length : [length * 0.4, 30].min.round(0)
  
  additional_products << {
    sku: sku,
    description: "ZINC PLATED DIN #{thread_type.name == 'FULL THREAD' ? '933' : '931'} HEX HEAD CAP SCREW #{thread_type.name} * #{size} X #{length}",
    short_description: "Zinc Plated Hex Cap Screw #{size} x #{length}mm",
    material: Material.find_by(code: "CS"),
    material_grade: MaterialGrade.find_by(name: "Class 8.8"),
    thread_type: thread_type,
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "ZN"),
    length: length,
    thread_length: thread_length,
    measurement_system: :metric,
    categories: [metric_hex_zinc]
  }
end

# Add plain steel hex head screws - imperial
10.times do |i|
  size = inch_sizes.sample
  length = inch_lengths.sample
  thread_type = [ThreadType.find_by(name: "FULL THREAD"), ThreadType.find_by(name: "PARTIAL THREAD")].sample
  
  # Generate appropriate SKU
  sku = "5018-#{rand(100000..999999)}"
  
  # Calculate thread length based on thread type and length
  thread_length = thread_type.name == "FULL THREAD" ? length : [length * 0.4, 2.0].min.round(2)
  
  additional_products << {
    sku: sku,
    description: "PLAIN STEEL HEX HEAD CAP SCREW #{thread_type.name} UNC * #{size} X #{length}\"",
    short_description: "Plain Steel Hex Cap Screw #{size} x #{length}\"",
    material: Material.find_by(code: "CS"),
    material_grade: MaterialGrade.find_by(name: "Grade 5"),
    thread_type: thread_type,
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: length,
    thread_length: thread_length,
    measurement_system: :inch,
    categories: [inch_hex_plain]
  }
end

# Add plain steel hex head screws - metric
10.times do |i|
  size = metric_sizes.sample
  length = metric_lengths.sample
  thread_type = [ThreadType.find_by(name: "FULL THREAD"), ThreadType.find_by(name: "PARTIAL THREAD")].sample
  
  # Generate appropriate SKU
  prefix = thread_type.name == "FULL THREAD" ? "5500" : "5511"
  size_code = size.split("-")[0][1..-1].rjust(3, '0')
  length_code = length.to_s.rjust(3, '0')
  sku = "#{prefix}-#{size_code}#{length_code}"
  
  # Calculate thread length based on thread type and length
  thread_length = thread_type.name == "FULL THREAD" ? length : [length * 0.4, 30].min.round(0)
  
  additional_products << {
    sku: sku,
    description: "PLAIN STEEL DIN #{thread_type.name == 'FULL THREAD' ? '933' : '931'} HEX HEAD CAP SCREW #{thread_type.name} * #{size} X #{length}",
    short_description: "Plain Steel Hex Cap Screw #{size} x #{length}mm",
    material: Material.find_by(code: "CS"),
    material_grade: MaterialGrade.find_by(name: "Class 8.8"),
    thread_type: thread_type,
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: length,
    thread_length: thread_length,
    measurement_system: :metric,
    categories: [metric_hex_plain]
  }
end

# Add brass screws for variety
5.times do |i|
  size = inch_sizes.sample
  length = inch_lengths.sample
  thread_type = ThreadType.find_by(name: "FULL THREAD")
  
  # Generate appropriate SKU
  sku = "8018-#{rand(100000..999999)}"
  
  additional_products << {
    sku: sku,
    description: "BRASS HEX HEAD CAP SCREW FULL THREAD UNC * #{size} X #{length}\"",
    short_description: "Brass Hex Cap Screw #{size} x #{length}\"",
    material: Material.find_by(code: "BR"),
    material_grade: MaterialGrade.find_by(name: "C36000"),
    thread_type: thread_type,
    head_type: HeadType.find_by(name: "HEX HEAD"),
    point_type: PointType.find_by(name: "STANDARD POINT"),
    finish: Finish.find_by(code: "PL"),
    length: length,
    thread_length: length,
    measurement_system: :inch,
    categories: [inch_hex]
  }
end

# Combine all products
all_products = products_data + additional_products

# Create products and their associations
all_products.each do |product_data|
  categories = product_data.delete(:categories)
  product = Product.create!(product_data)
  
  # Associate with categories
  categories.each do |category|
    ProductCategory.create!(product: product, category: category)
  end
end

puts "Created #{Product.count} products"
puts "Database seeding completed successfully!"