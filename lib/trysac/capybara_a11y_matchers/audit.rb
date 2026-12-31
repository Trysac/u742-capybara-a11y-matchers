# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Represents the result of an audit.
    class AuditResult
      # @return [Array<String>] the failure messages
      attr_reader :failures

      # @param failures [Array<String>] the failure messages
      def initialize(failures)
        @failures = failures.freeze
      end

      # @return [Boolean] true when there are no failures
      def passed?
        failures.empty?
      end
    end

    module_function

    # Run all accessibility checks (except those specified) on the given Capybara node.
    #
    # @param node [Capybara::Node::Base, Capybara::Node::Simple] the page or element to audit
    # @param except [Array<Symbol>] list of check names to skip
    # @return [AuditResult]
    # @raise [ArgumentError] when a rule name is unknown
    def audit(node, except: [])
      skipped = Array(except).map(&:to_sym)
      unknown = skipped - Checks::RULES
      raise ArgumentError, "Unknown rule(s): #{unknown.join(", ")}" unless unknown.empty?

      AuditResult.new(run_checks(node, skipped))
    end

    # @param node [Capybara::Node::Base, Capybara::Node::Simple] the page or element to audit
    # @param skipped [Array<Symbol>] check names to skip
    # @return [Array<String>]
    def run_checks(node, skipped)
      Checks::CHECKS.each_with_object([]) do |(rule, check), failures|
        failures.concat(check.call(node)) unless skipped.include?(rule)
      end
    end
  end
end
