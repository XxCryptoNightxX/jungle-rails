Rails.application.routes.draw do
  root "products#index"
  get "/catalog/:image", to: "products#image", as: :catalog_image, format: false, constraints: { image: /[a-zA-Z0-9_-]+\.(?:jpg|png)/ }
  resources :products, only: [:index, :show]
  resources :categories, only: [:show]
  resource :cart, only: [:show] do
    post :add_item
    post :remove_item
  end
  resources :orders, only: [:index, :create, :show]
  resource :account, only: [:new, :create]
  resource :session, only: [:new, :create, :destroy]
  namespace :admin do
    root "dashboard#show"
    resources :products, except: [:show]
    resources :categories, only: [:index, :create, :update]
  end
end
