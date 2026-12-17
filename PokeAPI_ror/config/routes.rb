Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resources :teams, only: [:create, :show] do
    member do
      patch "slots/:slot", to: "teams#update_slot"
      delete "slots/:slot", to: "teams#destroy_slot"
    end
  end
end
