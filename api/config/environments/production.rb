require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.cache_classes = true
  config.eager_load = true
  config.consider_all_requests_local = false
  config.public_file_server.enabled = false
  config.log_level = :info
  config.log_tags = [:request_id]
  config.action_controller.perform_caching = false
  config.cache_store = :null_store
  config.active_record.dump_schema_after_migration = false
end