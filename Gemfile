source "https://rubygems.org"

ruby "3.0.2"

gem "rails", "~> 7.1.5", ">= 7.1.5.1"
gem "pg", "~> 1.5.0"
gem "puma", ">= 5.0"

# Authentication
gem "bcrypt", "~> 3.1.7"
gem "jwt"

# CORS
gem "rack-cors"

# Pagination
gem "kaminari"

# AWS S3
gem "aws-sdk-s3"

# Windows timezone data
gem "tzinfo-data", platforms: %i[ mswin mswin64 mingw x64_mingw jruby ]

gem "bootsnap", require: false

group :development, :test do
  gem "debug", platforms: %i[ mri mswin mswin64 mingw x64_mingw ]
  gem "dotenv-rails"
  gem "rspec-rails"
  gem "rswag-specs"
end

gem "rswag-api"
gem "rswag-ui"
