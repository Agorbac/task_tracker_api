Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      patch 'tasks/:task_id/instances/:date', to: 'task_instances#update'
      resources :tasks
      resources :tags, only: [:index, :create, :destroy]
    end
  end
end