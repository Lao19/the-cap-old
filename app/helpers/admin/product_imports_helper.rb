module Admin::ProductImportsHelper
  def import_status_color(status)
    case status
    when 'pending'
      'warning'
    when 'processing'
      'info'
    when 'completed'
      'success'
    when 'failed'
      'danger'
    else
      'secondary'
    end
  end
end 