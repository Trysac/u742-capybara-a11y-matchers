# frozen_string_literal: true

require "trysac/capybara_a11y_matchers/version"
require "trysac/capybara_a11y_matchers/checks"
require "trysac/capybara_a11y_matchers/audit"
require "trysac/capybara_a11y_matchers/rspec"

# Namespace for the Trysac libraries.
module Trysac
  # Capybara matchers and checks for accessibility.
  module CapybaraA11yMatchers
  end
end

# Public top-level alias for the library namespace.
CapybaraA11yMatchers = Trysac::CapybaraA11yMatchers
