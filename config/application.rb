require_relative "boot"

require "rails"
require "active_record/railtie"
require "action_controller/railtie"
require "action_view/railtie"
require "sprockets/railtie"

Bundler.require(*Rails.groups)

module PsiDispeging
  class Application < Rails::Application
    config.load_defaults 7.1

    config.i18n.available_locales = [:en]
    config.i18n.default_locale = :en
    config.time_zone = "Bratislava"

    config.autoload_lib(ignore: %w(assets tasks))
  end
end
