class ApplicationController < ActionController::Base
  include Pundit::Authorization

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :configure_permitted_parameters, if: :devise_controller?

  helper_method :logged_in?, :unread_alerts_count

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def logged_in?
    user_signed_in?
  end

  def require_admin!
    authenticate_user!
    unless current_user&.admin?
      flash[:alert] = "Access restricted to administrators."
      redirect_to root_path
    end
  end

  def unread_alerts_count
    return 0 unless user_signed_in?
    Alert.where("user_id = ? OR user_id IS NULL", current_user.id).unread.count
  end

  def configure_permitted_parameters
    added_attrs = [:name, :phone_number, :travel_preference, :default_currency, :bio]
    devise_parameter_sanitizer.permit(:sign_up, keys: added_attrs)
    devise_parameter_sanitizer.permit(:account_update, keys: added_attrs)
  end

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_back(fallback_location: root_path)
  end
end
