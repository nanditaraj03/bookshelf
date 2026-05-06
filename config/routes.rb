Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  get 'books/search', to: 'books#search', as: :search_books
  resources :books
  root "books#index"

  namespace :api do
    namespace :v1 do
      get 'books/search', to: 'books#search'
      resources :books, only: %i[index show create update destroy]
    end
  end
end