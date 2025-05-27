class ProductImport < ApplicationRecord
  has_one_attached :file
  has_one_attached :error_report
  
  validates :file, presence: true
  validate :file_must_be_csv
  
  enum :status, {
    pending: 0,
    processing: 1,
    completed: 2,
    failed: 3
  }
  
  def process
    update(status: :processing)
    
    # Get the file content as a string
    file_content = file.download.force_encoding('UTF-8')
    
    service = ProductImportService.new(file_content)
    service.process
    
    update(
      status: :completed,
      processed_count: service.processed_count,
      error_count: service.errors.size
    )
    
    # Attach error report if there are errors
    if service.errors.any?
      error_file = generate_error_report(service.errors)
      error_report.attach(
        io: File.open(error_file),
        filename: "import_errors_#{Time.current.strftime('%Y%m%d_%H%M%S')}.csv",
        content_type: 'text/csv'
      )
    end
  rescue StandardError => e
    update(status: :failed, error_message: e.message)
  end
  
  private
  
  def file_must_be_csv
    return unless file.attached?
    
    unless file.content_type == 'text/csv'
      errors.add(:file, 'must be a CSV file')
    end
  end
  
  def generate_error_report(errors)
    error_file = Rails.root.join('tmp', "import_errors_#{Time.current.strftime('%Y%m%d_%H%M%S')}.csv")
    
    CSV.open(error_file, 'w') do |csv|
      csv << ['SKU', 'Error']
      errors.each do |error|
        csv << [error[:sku], error[:error]]
      end
    end
    
    error_file
  end
end 