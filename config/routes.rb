Rails.application.routes.draw do
  devise_for :users

  # Logged in users see their perfumes, visitors see the home page
  authenticated :user do
    root to: "perfumes#index", as: :authenticated_root
  end
  root to: "pages#home"

  resources :folders, only: [:create, :update, :destroy]
  resources :perfumes, only: [:index, :show, :create, :update, :destroy]
  resources :accords, only: [:index, :show, :create, :update, :destroy]
  resources :ingredients, only: [:index, :new, :create, :edit, :update, :destroy]

  resources :versions, only: [:show, :update, :destroy] do
    resources :formula_items, only: [:create]
  end
  post "versions/:id/copy", to: "versions#copy", as: :copy_version
  get "versions/:id/summary", to: "versions#summary", as: :summary_version
  patch "versions/:version_id/formula_items/sort", to: "formula_items#sort", as: :sort_formula_items

  resources :formula_items, only: [:update, :destroy]

  get "up" => "rails/health#show", as: :rails_health_check
end
