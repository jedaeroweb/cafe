# SNS 로그인. 주소는 /users/auth/:provider, 결과는 Users::OmniauthCallbacksController 가 받는다
OmniAuth.config.path_prefix = '/users/auth'
OmniAuth.config.logger = Rails.logger
OmniAuth.config.on_failure = ->(env) { Users::OmniauthCallbacksController.action(:failure).call(env) }

Rails.application.config.middleware.use OmniAuth::Builder do
  provider :naver, ENV['NAVER_KEY'], ENV['NAVER_SECRET']
  provider :facebook, ENV['FACEBOOK_APP_ID'], ENV['FACEBOOK_APP_SECRET']
  provider :google_oauth2, ENV['GOOGLE_CLIENT_ID'], ENV['GOOGLE_CLIENT_SECRET'], {}
  provider :twitter, ENV['TWITTER_KEY'], ENV['TWITTER_SECRET'], scope: 'email'
  provider :apple, ENV['CLIENT_ID'], '', {
    scope: 'email name',
    team_id: ENV['TEAM_ID'],
    key_id: ENV['KEY_ID'],
    pem: ENV['PRIVATE_KEY']
  }
end
