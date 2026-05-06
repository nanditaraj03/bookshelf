require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module Bookshelf
  ENV["MARIADB_TLS_DISABLE_PEER_VERIFICATION"] = "1"

  class Application < Rails::Application
    config.load_defaults 8.1
    config.autoload_lib(ignore: %w[assets tasks])

    config.to_prepare do
      Dir[Rails.root.join('app/indices/*.rb')].sort.each do |f|
        load f unless ThinkingSphinx::Configuration.instance.indices.map(&:name).include?('book_core')
      end
    end
  end
end