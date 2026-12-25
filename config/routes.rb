Rails.application.routes.draw do
  root 'orders#new'

  resources :products
  resources :orders
  resources :user_branches

  # 가입 없이 체험하기
  post 'demo', to: 'demo_sessions#create', as: 'demo_session'


  # 회원 인증
  get 'users/login', to: 'users/sessions#new', as: :new_user_session
  post 'users/login', to: 'users/sessions#create', as: :user_session
  delete 'users/logout', to: 'users/sessions#destroy', as: :destroy_user_session
  resource :user_password, path: 'users/password', controller: 'users/passwords', only: [:new, :create, :edit, :update]
  resource :user_registration, path: 'users', controller: 'users/registrations', except: [:show]

  # SNS 로그인. 설정된 서비스는 OmniAuth 미들웨어가 먼저 처리한다
  match 'users/auth/:provider', to: 'users/omniauth_callbacks#passthru', via: [:get, :post], as: :user_omniauth_authorize
  match 'users/auth/:provider/callback', to: 'users/omniauth_callbacks#create', via: [:get, :post], as: :user_omniauth_callback

  # 관리자 로그인
  get 'admins/login', to: 'admins/sessions#new', as: :new_admin_session
  post 'admins/login', to: 'admins/sessions#create', as: :admin_session

  # 관리자
  scope 'admin', module: 'admin', as: 'admin' do
    get '/' => 'orders#index', as: 'admin_root'
    get 'branches/switch/:id', :to=>'branches#switch', as: 'branch_switch'

    resources :admins
    resources :accounts
    resources :product_categories
    resources :products
    resources :orders
    resources :groups
    resources :users
    resources :points
    resources :branches
  end
end
