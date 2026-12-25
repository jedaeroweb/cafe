require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Cafe
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w(assets tasks))

    # The default locale is :en and all translations from config/locales/*.rb,yml are auto loaded.
    #config.i18n.load_path += Dir[Rails.root.join('locales', '*.{rb,yml}').to_s]

    config.i18n.available_locales = [:ko, :en,  :ja, :'zh-CN']

    config.i18n.default_locale = :ko
    config.i18n.fallbacks = [:ko]
    config.i18n.enforce_available_locales = true

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    config.time_zone = 'Seoul'

    # "체험하기" 버튼으로 로그인할 계정의 이메일. 비어 있으면 버튼이 보이지 않는다.
    # 관리자 권한이 있는 계정은 사용할 수 없다.
    config.x.demo_user_email = ENV['DEMO_USER_EMAIL'].presence
    # config.eager_load_paths << Rails.root.join("extras")
  end
end
