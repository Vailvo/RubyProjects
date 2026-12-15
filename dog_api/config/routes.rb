Rails.application.routes.draw do
  root "dogs#index"
  resources :dogs, only: [:index, :show, :create, :update, :destroy]
end