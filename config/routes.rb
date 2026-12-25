Rails.application.routes.draw do
  devise_for :users
  get "/comments/new", to: "comments#new", as: :new_comment, constraints: ->(req) { req.xhr? }
  resources :comments, except: [:index, :new]
  get "/posts/catalog"
  get "/posts/new", to: "posts#new", as: :new_post, constraints: ->(req) { req.xhr? }
  resources :posts, except: [:new]
  root to: "posts#index"
end
