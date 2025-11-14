module OrganizationScoped
  extend ActiveSupport::Concern

  included do
    before_action :require_organization
    helper_method :current_organization
  end

  private

  def current_organization
    @current_organization ||= find_organization
  end

  def find_organization
    # Try to find organization from subdomain, path, or session
    org = find_from_subdomain || find_from_path || find_from_session

    # If no organization found, use user's primary organization
    org || current_user&.primary_organization
  end

  def find_from_subdomain
    return unless request.subdomain.present?
    Organization.find_by(slug: request.subdomain)
  end

  def find_from_path
    return unless params[:organization_id].present?
    current_user.organizations.find_by(slug: params[:organization_id])
  end

  def find_from_session
    return unless session[:current_organization_id].present?
    current_user.organizations.find_by(id: session[:current_organization_id])
  end

  def require_organization
    return if current_organization.present?

    redirect_to new_organization_path, alert: "Please create or select an organization first."
  end

  def set_current_organization(organization)
    session[:current_organization_id] = organization.id
    @current_organization = organization
  end

  def authorize_organization_access!(role: :member)
    membership = current_user.organization_memberships.find_by(organization: current_organization)

    unless membership&.active?
      redirect_to root_path, alert: "You don't have access to this organization."
      return
    end

    case role
    when :owner
      unless membership.owner?
        redirect_to root_path, alert: "You must be an owner to perform this action."
      end
    when :admin
      unless membership.owner? || membership.admin?
        redirect_to root_path, alert: "You must be an admin to perform this action."
      end
    end
  end
end
