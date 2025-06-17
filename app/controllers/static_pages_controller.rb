class StaticPagesController < ApplicationController
  def home
    @categories = Category.visible
                         .where(parent_id: nil)
                         .order(display_order: :asc, name: :asc)
                         .limit(4)
    
    @featured_products = Product.active
                               .includes(:material, :material_grade, :thread_type, :head_type, :point_type, :finish, :drive_type)
                               .order(created_at: :desc)
                               .limit(4)
  end

  def home2
  end

  def home3
  end

  def home4
  end

  def home5
  end

  def home6
    @categories = Category.visible
                         .where(parent_id: nil)
                         .order(display_order: :asc, name: :asc)
  end

  def help
  end
end
