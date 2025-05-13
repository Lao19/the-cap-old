# lib/tasks/import_products.rake
require 'csv'

namespace :import do
  desc "Import products from CSV file"
  task :products, [:file_path] => :environment do |t, args|
    file_path = args[:file_path] || Rails.root.join('products.csv')
    language = ENV['LANGUAGE'] || 'en'

    unless File.exist?(file_path)
      puts "Error: File not found at #{file_path}"
      exit
    end

    puts "Starting import from #{file_path} in #{language.upcase} language..."
    
    service = ProductImportService.new(file_path, language)
    service.process
  end
end