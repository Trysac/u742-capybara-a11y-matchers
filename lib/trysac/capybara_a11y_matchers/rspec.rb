# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # RSpec matchers for accessibility checks.
    # Include this module in your RSpec configuration:
    #   RSpec.configure do |config|
    #     config.include CapybaraA11yMatchers::RSpec
    #   end
    module RSpec
      # Defines a matcher that calls a check callable.
      # @param name [Symbol] matcher name
      # @param checker [#call] callable receiving the Capybara node
      # @return [void]
      def self.define_check_matcher(name, checker)
        ::RSpec::Matchers.define(name) do
          match do |actual|
            @failures = checker.call(actual)
            @failures.empty?
          end
          failure_message { |_actual| "Expected no accessibility failures, but found:\n#{@failures.join("\n")}" }
          failure_message_when_negated { |_actual| "Expected accessibility failures, but none were found" }
        end
      end

      checks = Trysac::CapybaraA11yMatchers::Checks::CHECKS
      define_check_matcher(:have_accessible_names, checks[:accessible_names])
      define_check_matcher(:have_labelled_fields, checks[:labelled_fields])
      define_check_matcher(:have_ordered_headings, checks[:ordered_headings])
      define_check_matcher(:have_valid_aria, checks[:valid_aria])
      define_check_matcher(:have_unique_ids, checks[:unique_ids])
      define_check_matcher(:have_contrast, checks[:contrast])
      define_check_matcher(:have_no_positive_tabindex, checks[:no_positive_tabindex])

      ::RSpec::Matchers.define :have_landmarks do |role|
        match do |actual|
          @failures = Trysac::CapybaraA11yMatchers::Checks.check_landmarks(actual, role)
          @failures.empty?
        end

        failure_message do |_actual|
          "Expected exactly one visible #{role} landmark, but found failures:\n#{@failures.join("\n")}"
        end

        failure_message_when_negated do |_actual|
          "Expected not to find exactly one visible #{role} landmark, but did"
        end
      end

      ::RSpec::Matchers.define :be_accessible do |*args, **kwargs|
        options = kwargs
        options = args.last if options.empty? && args.last.is_a?(Hash)
        match do |actual|
          except = options[:except] || []
          @result = Trysac::CapybaraA11yMatchers.audit(actual, except: except)
          @result.passed?
        end

        failure_message do |_actual|
          "Expected page to be accessible, but found failures:\n#{@result.failures.join("\n")}"
        end

        failure_message_when_negated do |_actual|
          "Expected page to have accessibility failures, but none were found"
        end
      end
    end
  end
end
