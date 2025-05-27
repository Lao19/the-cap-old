class Admin::ProductImportsController < Admin::BaseController
  def index
    @imports = ProductImport.order(created_at: :desc)
  end

  def new
    @import = ProductImport.new
  end

  def create
    @import = ProductImport.new(import_params)
    
    if @import.save
      # Process the import in a background job
      ProductImportJob.perform_later(@import)
      
      redirect_to admin_product_imports_path, notice: 'Import started. You will be notified when it completes.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @import = ProductImport.find(params[:id])
  end

  private

  def import_params
    params.require(:product_import).permit(:file)
  end
end 