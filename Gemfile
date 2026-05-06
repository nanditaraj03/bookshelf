source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '3.3.11'

gem 'rails', '~> 8.1'
gem 'mysql2', '~> 0.5'                        
gem 'puma', '~> 6.0'

gem 'tzinfo-data', platforms: %i[ windows jruby ]

# Search
gem 'ts-delayed-delta', '~> 2.1'          # Real-time index updates via delayed_job

# Cache
gem 'redis', '~> 5.0'                     # Redis client
gem 'connection_pool', '~> 2.4'           # Thread-safe Redis pool

# MongoDB (for rake task audit logs)
gem 'mongoid', '~> 9.0'                   # MongoDB ODM

# Image upload
gem 'active_storage_validations'
gem 'image_processing', '~> 1.2'

# Background jobs (for delta indexing)
gem 'delayed_job_active_record', '~> 4.1'

# Mailer
gem 'letter_opener', group: :development  # Preview emails in browser during dev

# Serialization
gem 'jbuilder', '~> 2.11'

# Pagination
gem 'kaminari', '~> 1.2'

group :development, :test do
  gem 'rspec-rails', '~> 8.0'
  gem 'factory_bot_rails'
  gem 'faker'
  gem 'pry-rails'
end

group :development do
  gem 'annotate'
end
gem "bootsnap", "~> 1.24"
