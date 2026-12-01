# frozen_string_literal: true

source "https://rubygems.org"

git_source(:github) { |repo_name| "https://github.com/#{repo_name}" }

# Specify your gem's dependencies in action_tracer.gemspec
gemspec

rails_version = ENV['RAILS_VERSION']
if rails_version
  version = "~> #{rails_version}.0"
  %w[actionpack activesupport railties].each do |gem_name|
    gem gem_name, version
  end
  # Rails 7.2.4 requires minitest < 6. Without this, Bundler keeps the newest
  # minitest and falls back to Rails 7.2.3.
  gem "minitest", "< 6" if rails_version == "7.2"
else
  %w[actionpack activesupport railties].each do |gem_name|
    gem gem_name
  end
end
