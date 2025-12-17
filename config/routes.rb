Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  # get   "/me",      to: "api/v1/users#me"
  # patch "/me",      to: "api/v1/users#update_me"


  namespace :api do
    namespace :v1 do
      post  "/sign_up", to: "users#create"
      post  "/sign_in", to: "sessions#create"
      get "monster/:id", to: "monsters#show"
      get "current_monster", to: "users_monsters#show"
      post "/chats", to: "chats#create"
      get "/chats", to: "chats#index"
      post "/new_monster", to: "users_monsters#create"
      post "/evolve", to: "evolves#create"
      post "/email_registration", to: "email_registrations#create"
      post "/email_confirmation", to: "email_verifications#create"
    end
  end


  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
