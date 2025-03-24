class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  layout :set_layout
  
  private
  
  def set_layout
    if user_signed_in? && (current_user.employee? || current_user.admin?)
      "admin"
    else
      "application"
    end
  end
end
