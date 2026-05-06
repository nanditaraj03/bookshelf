ENV["MARIADB_TLS_DISABLE_PEER_VERIFICATION"] = "1"


Rails.application.config.after_initialize do
  unless ThinkingSphinx::Configuration.instance.indices.any?
    Dir[Rails.root.join('app/indices/*.rb')].each { |f| load f }
  end
end

# 🔥 FORCE disable SSL completely
ThinkingSphinx::Configuration.instance.settings['mysql_ssl'] = false