
class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
 
  # Every page needs a logged-in player unless a controller skips this
  # (SessionsController and UsersController skip it for login and sign-up).
  before_action :require_login
 
  # Lets the views use these too, e.g. to show who is logged in.
  helper_method :current_user, :logged_in?
 
  private
 
  # The player whose id was saved in the session at login, or nil.
  def current_user
    return nil unless session[:user_id]
 
    @current_user ||= User.find_by(id: session[:user_id])
  end
 
  def logged_in?
    current_user.present?
  end
 
  def require_login
    return if logged_in?
 
    redirect_to login_path, alert: "Please log in first."
  end
end