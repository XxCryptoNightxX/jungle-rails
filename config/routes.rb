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
  post "/orders/:id/test-checkout", to: "test_payments#create", as: :order_test_checkout
  post "/orders/:id/test-checkout/cancel", to: "test_payments#destroy", as: :cancel_order_test_checkout
  post "/stripe/webhook", to: "stripe_webhooks#create"
  resource :account, only: [:new, :create]
  resource :session, only: [:new, :create, :destroy]
  namespace :admin do
    root "dashboard#show"
    resources :products, except: [:show]
    resources :categories, only: [:index, :create, :update]
  end
end
