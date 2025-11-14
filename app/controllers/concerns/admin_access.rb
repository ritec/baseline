module AdminAccess
  extend ActiveSupport::Concern

  included do
    before_action :require_admin
    layout 'admin'
  end

  private

  def require_admin
    unless current_user&.admin?
      redirect_to root_path, alert: "You must be an administrator to access this area."
    end
  end
end
