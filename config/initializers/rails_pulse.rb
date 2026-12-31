RailsPulse.configure do |config|
  config.enabled = !Rails.env.test?
  config.connects_to = { database: { writing: :rails_pulse, reading: :rails_pulse } }
  config.ignored_routes = ['/up', %r{\A/cable}]
  config.track_exceptions = false
  config.track_jobs = true
  config.full_retention_period = 14.days

  config.mount_dashboard = false
  config.authentication_enabled = true
  config.authentication_method = proc { head :not_found }

  config.api_token = Rails.application.credentials.rails_pulse_api_token
end
