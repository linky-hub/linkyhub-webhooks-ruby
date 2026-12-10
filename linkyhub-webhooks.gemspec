# frozen_string_literal: true

require_relative "lib/linkyhub/webhooks"

Gem::Specification.new do |s|
  s.name        = "linkyhub-webhooks"
  s.version     = LinkyHub::Webhooks::VERSION
  s.summary     = "Verify Linky Hub webhook deliveries (Standard Webhooks)."
  s.description = "Checks Linky Hub webhook signatures and timestamps. No dependencies."
  s.authors     = ["Linky Hub"]
  s.homepage    = "https://github.com/linky-hub/linkyhub-webhooks-ruby"
  s.license     = "MIT"
  s.required_ruby_version = ">= 3.1"
  s.files       = Dir["lib/**/*.rb", "README.md", "LICENSE"]
  s.metadata    = { "source_code_uri" => s.homepage, "documentation_uri" => "https://linkyhub.net/docs/webhooks", "rubygems_mfa_required" => "true" }
end
