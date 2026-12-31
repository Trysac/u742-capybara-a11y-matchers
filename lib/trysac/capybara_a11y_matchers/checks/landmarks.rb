# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # Checks that a given landmark role occurs exactly once in the visible content.
      # @param node [Capybara::Node::Base, Capybara::Node::Simple]
      # @param role [Symbol] landmark role name
      # @return [Array<String>]
      def check_landmarks(node, role = :main)
        selector = LANDMARK_SELECTORS[role.to_sym]
        raise ArgumentError, "Unknown landmark role: #{role}" unless selector

        count = node.all(selector, visible: false).count { |element| visible_element?(element) }
        count == 1 ? [] : ["Expected 1 visible #{role} landmark, found #{count}"]
      end
    end
  end
end
