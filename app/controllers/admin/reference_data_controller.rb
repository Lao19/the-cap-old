class Admin::ReferenceDataController < Admin::BaseController
  before_action :set_model_class, except: [:index]
  before_action :set_record, only: [:edit, :update, :destroy]
  
  ALLOWED_MODELS = {
    "materials" => Material,
    "material_grades" => MaterialGrade,
    "thread_types" => ThreadType,
    "head_types" => HeadType,
    "point_types" => PointType,
    "drive_types" => DriveType,
    "finishes" => Finish
  }
  
  def index
    @model_stats = {}
    ALLOWED_MODELS.each do |key, model_class|
      @model_stats[key] = {
        name: model_class.model_name.human.pluralize,
        count: model_class.count,
        product_count: count_related_products(model_class)
      }
    end
  end
  
  def show
    @records = @model_class.all
    @new_record = @model_class.new
    
    # For MaterialGrade, we need to provide materials for the dropdown
    @materials = Material.all if @model_class == MaterialGrade
  end
  
  def create
    @record = @model_class.new(record_params)
    
    if @record.save
      redirect_to admin_reference_data_show_path(model: params[:model]), notice: "#{@model_class.model_name.human} was successfully created."
    else
      @records = @model_class.all
      @new_record = @record
      @materials = Material.all if @model_class == MaterialGrade
      render :show, status: :unprocessable_entity
    end
  end
  
  def edit
    @materials = Material.all if @model_class == MaterialGrade
  end
  
  def update
    if @record.update(record_params)
      redirect_to admin_reference_data_show_path(model: params[:model]), notice: "#{@model_class.model_name.human} was successfully updated."
    else
      @materials = Material.all if @model_class == MaterialGrade
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    if @record.products.any?
      redirect_to admin_reference_data_show_path(model: params[:model]), alert: "Cannot delete this record because it is used by #{@record.products.count} products."
    else
      @record.destroy
      redirect_to admin_reference_data_show_path(model: params[:model]), notice: "#{@model_class.model_name.human} was successfully deleted."
    end
  end
  
  private
  
  def set_model_class
    unless ALLOWED_MODELS.key?(params[:model])
      redirect_to admin_reference_data_path, alert: "Invalid model specified."
      return
    end
    
    @model_class = ALLOWED_MODELS[params[:model]]
    @model_name = @model_class.model_name.human
    @model_name_plural = @model_class.model_name.human.pluralize
  end
  
  def set_record
    @record = @model_class.find(params[:id])
  end
  
  def record_params
    case @model_class.to_s
    when "MaterialGrade"
      params.require(:material_grade).permit(:name, :material_id)
    when "Material", "Finish"
      params.require(params[:model].singularize.to_sym).permit(:name, :code)
    else
      params.require(params[:model].singularize.to_sym).permit(:name)
    end
  end
  
  def count_related_products(model_class)
    case model_class.to_s
    when "Material"
      Product.where.not(material_id: nil).count
    when "MaterialGrade"
      Product.where.not(material_grade_id: nil).count
    when "ThreadType"
      Product.where.not(thread_type_id: nil).count
    when "HeadType"
      Product.where.not(head_type_id: nil).count
    when "PointType"
      Product.where.not(point_type_id: nil).count
    when "DriveType"
      Product.where.not(drive_type_id: nil).count
    when "Finish"
      Product.where.not(finish_id: nil).count
    else
      0
    end
  end
end 