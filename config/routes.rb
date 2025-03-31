Rails.application.routes.draw do
  devise_for :users
  root "static_pages#home"

  # Catalog routes
  resources :catalog, only: [:index, :show]
  get 'product/:id', to: 'catalog#show_product', as: :product

  namespace :admin do
    get 'dashboard', to: 'dashboard#index', as: :dashboard
    resources :categories
    resources :products
    
    # Reference Data routes
    get 'reference_data', to: 'reference_data#index'
    get 'reference_data/:model', to: 'reference_data#show', as: 'reference_data_show'
    post 'reference_data/:model', to: 'reference_data#create', as: 'reference_data_create'
    get 'reference_data/:model/:id/edit', to: 'reference_data#edit', as: 'edit_reference_data'
    patch 'reference_data/:model/:id', to: 'reference_data#update', as: 'reference_data_update'
    delete 'reference_data/:model/:id', to: 'reference_data#destroy', as: 'reference_data_destroy'
    
    root to: 'dashboard#index'
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
