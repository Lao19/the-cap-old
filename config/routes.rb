Rails.application.routes.draw do
  get "applications/new"
  get "applications/create"
  devise_for :users, controllers: { registrations: 'users/registrations' }
  get 'home5', to: 'static_pages#home5'
  get 'home4', to: 'static_pages#home4'
  get 'home3', to: 'static_pages#home3'
  get 'home2', to: 'static_pages#home2'
  get 'home', to: 'static_pages#home'
  get 'help', to: 'static_pages#help'
  root "static_pages#home6"

  # Application routes
  resources :applications, only: [:new, :create]

  # Catalog routes
  resources :catalog, only: [:index, :show] do
    collection do
      get 'material_options'
      get 'material_grade_options'
      get 'thread_type_options'
      get 'head_type_options'
      get 'point_type_options'
      get 'finish_options'
      get 'drive_type_options'
      get 'dependent_length_options'
      get 'dependent_diameter_options'
      get 'dependent_thread_length_options'
    end
  end
  get 'product/:id', to: 'catalog#show_product', as: :product

  # Cart routes
  resource :cart, only: [:show, :update, :destroy]
  resources :cart_items, only: [:create, :update, :destroy]
  
  # Quote routes
  # resources :quotes, except: [:edit, :update] do
  #   member do
  #     post :submit
  #     post :duplicate
  #     post :accept
  #     post :decline
  #     post :create_order
  #   end
  # end
  #
  # Only allow new/create for quotes (customers can only create quotes, not view them)
  resources :quotes, only: [:new, :create]
  
  # Order routes
  # resources :orders, only: [:index, :show]
  
  # Company profile routes
  resource :company_profile, only: [:show, :edit, :update]

  namespace :admin do
    get "applications/index"
    get "applications/show"
    get 'dashboard', to: 'dashboard#index', as: :dashboard
    resources :categories do
      delete 'images/:id', to: 'categories#remove_image', as: :image
    end
    resources :products do
      delete 'delete_image', on: :member
    end
    resources :users
    resources :product_imports, only: [:index, :new, :create, :show]
    resources :company_profiles, only: [:new, :create, :edit, :update]
    
    # Admin applications routes
    resources :applications, only: [:index, :show] do
      member do
        post :approve
        post :reject
      end
    end
    
    # Admin quotes routes
    resources :quotes do
      resources :quote_items, only: [:update]
      member do
        post :approve
        post :reject
        post :assign
        post :add_product
        post :remove_product
        get :download_csv
      end
    end
    
    # Admin orders routes
    resources :orders do
      member do
        post :ship
        post :deliver
        post :cancel
      end
    end
    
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
