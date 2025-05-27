class ProductImportJob < ApplicationJob
  queue_as :default
  
  def perform(import)
    import.process
  end
end 