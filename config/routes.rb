Rails.application.routes.draw do
  root "matches#index" # lobby: list of open matches
  # URL '/'

  # Accounts
  resources :users
  # sign up
  get    "login",  to: "sessions#new"
  post   "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy"
  # URL /users/, /users/new/, /login/

  # Matches
  resources :matches, only: [ :index, :create, :show ] do
    member do
      post :join # second player joins as black
      post :resign # forfeit -> status abandoned
    end
    resources :plays, only: [ :create ], controller: "match_plays"   # submit a move
  end
  # URL /matches/

  get "up" => "rails/health#show", as: :rails_health_check
end
