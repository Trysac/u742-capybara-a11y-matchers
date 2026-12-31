# frozen_string_literal: true

# Starts SimpleCov before RSpec loads the library (`rspec --require ./scripts/coverage.rb`, run by scripts/check.rb).
# Line coverage of lib/ only; every file of lib/ counts, loaded or not. The report goes to FABRICA_COVERAGE_DIR (a
# temporary folder chosen by check.rb), never into the repository. Factory-owned file: agents must not edit it.

require "simplecov"

SimpleCov.root(Dir.pwd)
SimpleCov.coverage_dir(ENV.fetch("FABRICA_COVERAGE_DIR", "coverage"))
SimpleCov.formatter = SimpleCov::Formatter::SimpleFormatter
SimpleCov.print_errors(false)
SimpleCov.start do
  enable_coverage :line
  cover "lib/**/*.rb"
  skip %r{\A/(?!lib/)}
end
