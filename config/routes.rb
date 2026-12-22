Rails.application.routes.draw do
  # Authentication routes
  resource :session
  resources :passwords, param: :token

  # Root path
  root "dashboard#index"

  # Dashboard
  get "dashboard", to: "dashboard#index", as: :dashboard

  # Organizations
  resources :organizations do
    member do
      post :switch
    end
    resources :members, controller: "organization_members" do
      member do
        patch :update_role
      end
    end
    resources :settings, only: [ :index, :update ], controller: "organization_settings"
  end

  # Notifications
  resources :notifications, only: [ :index ] do
    member do
      post :mark_as_read
    end
    collection do
      post :mark_all_as_read
    end
  end

  # Admin area
  namespace :admin do
    root "dashboard#index"
    resources :users, only: [ :index, :show, :edit, :update ] do
      member do
        post :impersonate
        post :toggle_admin
      end
    end
    resources :feature_flags
    resources :organizations, only: [ :index, :show ]
    resources :audit_logs, only: [ :index, :show ]
  end

  # API routes
  namespace :api do
    namespace :v1 do
      resources :organizations, only: [ :index, :show ]
      resources :users, only: [ :show, :update ]
    end
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # PWA files
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
