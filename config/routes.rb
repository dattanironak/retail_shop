Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  root "home#index"

  resources :items, only: [:index, :new, :create, :edit, :update] do
    collection do
      post :import
      get :demo_template
    end
  end
  resources :categories, only: [:index, :create]
  resources :stocks, only: [:index, :create]
  resources :bills, only: [:index, :new, :create, :show]
  get "stock_check", to: "stock_checks#index"
end
