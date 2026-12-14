class UsersController < ApplicationController
  # New players can't be logged in yet.
  skip_before_action :require_login, only: %i[new create]

  # GET /signup - shows the sign-up form.
  def new
    @user = User.new
  end

  def index
    @users = User.all
  end

  # POST /users - creates the account and logs the new player in.
  def create
    @user = User.new(user_params)

    if @user.save
      session[:user_id] = @user.id
      redirect_to matches_path, notice: "Account created."
    else
      # Show the form again; @user.errors says what went wrong.
      render :new, status: :unprocessable_content
    end
  end

  private

  # Only lets these three fields through from the form ("strong parameters").
  def user_params
    params.require(:user).permit(:username, :password, :password_confirmation)
  end
  
end
