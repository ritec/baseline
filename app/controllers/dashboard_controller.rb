class DashboardController < ApplicationController
  before_action :resume_session

  def index
    @organizations = current_user.organizations.order(:name)
    @recent_notifications = current_user.notifications.recent.limit(5)
    @unread_count = current_user.unread_notifications_count
  end
end
