class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  protected

  # Redirige a la página de inicio después de que un usuario inicie sesión
  def after_sign_in_path_for(resource)
    root_path
  end

  # Redirige a la página de inicio después de que un usuario cierre sesión
  def after_sign_out_path_for(resource_or_scope)
    root_path
  end
end
