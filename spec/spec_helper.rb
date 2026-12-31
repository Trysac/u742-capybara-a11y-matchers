# frozen_string_literal: true

require "trysac/capybara_a11y_matchers"
require "capybara/rspec"
require "rack/test"
require_relative "support/rack_app"

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end
  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end
  config.disable_monkey_patching!
  config.warnings = true
  config.order = :random
  Kernel.srand config.seed

  config.include Capybara::DSL
  config.include Capybara::RSpecMatchers
  config.include CapybaraA11yMatchers::RSpec

  Capybara.app = RackApp
  Capybara.default_driver = :rack_test
end
