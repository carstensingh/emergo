class SessionsController < ApplicationController
  # You can't require a login to reach the login page.
  skip_before_action :require_login, only: %i[new create]

  # GET /login - shows the login form.
  def new
  end

  # POST /login - checks the username and password.
  def create
    user = User.find_by(username: params[:username])

    # authenticate comes from has_secure_password on the User model. It hashes
    # the typed password and compares it with password_digest. It returns the
    # user on a match and false otherwise.
    if user&.authenticate(params[:password])
      session[:user_id] = user.id
      redirect_to matches_path, notice: "Welcome, #{user.username}!"
    else
      flash.now[:alert] = "Wrong username or password."
      render :new, status: :unprocessable_entity
    end
  end

  # DELETE /logout - forgets who is logged in.
  def destroy
    reset_session
    redirect_to login_path, notice: "Logged out."
  end
end
