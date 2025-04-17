Rails.application.routes.draw do
  resources :jobs, only: :index do
    member do
      patch :update_status
    end
  end

  root "jobs#index"
end
