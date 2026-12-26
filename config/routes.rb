Rails.application.routes.draw do
  # DEMO=true 이면 프로그램 안내 화면이 첫 화면이고, 아니면 주문 화면이 첫 화면이다
  constraints(->(_request) { DemoHelper.demo? }) do
    get '/', to: 'home#index', as: :demo_home
    resources :faqs, only: [:index]
    resource :manual, only: [:show]
  end

  resources :products
  # root 보다 먼저 두어야 주문 화면의 분류, 페이지 링크가 "/" 가 아니라 /orders/new 로 만들어진다 (DEMO=true 이면 "/" 는 안내 화면)
  resources :orders
  root 'orders#new'

  resources :user_branches

  # 가입 없이 체험하기
  post 'demo', to: 'demo_sessions#create', as: 'demo_session'


  # 회원 인증
  get 'users/login', to: 'users/sessions#new', as: :new_user_session
  post 'users/login', to: 'users/sessions#create', as: :user_session
  # 주소창에 직접 입력해도(GET) 로그아웃된다
  match 'users/logout', to: 'users/sessions#destroy', via: [:get, :delete], as: :destroy_user_session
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

    resources :admins do
      patch :toggle_enable, on: :member
    end
    resources :product_categories do
      patch :sort, on: :collection
      patch :toggle_enable, on: :member
    end
    resources :products do
      patch :sort, on: :collection
      patch :toggle_enable, on: :member
    end
    resources :orders
    resources :groups
    resources :users do
      patch :toggle_enable, on: :member
    end
    resources :points
    resources :branches
  end
end
