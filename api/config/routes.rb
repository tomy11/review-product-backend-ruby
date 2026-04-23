Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      namespace :auth do
        post "register", to: "auth/registrations#create"
        post "login", to: "auth/login#create"
      end

      get "products", to: "products#index"
      get "products/:slug", to: "products#show"
      get "products/:slug/reviews", to: "reviews#index"
      post "products/:slug/reviews", to: "reviews#create"

      delete "reviews/:id", to: "reviews#destroy"

      get "users/me/reviews", to: "users#my_reviews"
    end
  end

  get "health", to: proc { [200, {}, ["ok"]] }
end