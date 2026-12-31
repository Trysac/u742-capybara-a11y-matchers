# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # Checks that no element has a positive tabindex.
      # @param node [Capybara::Node::Base, Capybara::Node::Simple]
      # @return [Array<String>]
      def check_no_positive_tabindex(node)
        candidates = node.all("[tabindex]", visible: false)
                         .select { |element| visible_element?(element) }
        candidates.filter_map { |element| positive_tabindex_failure(element) }
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String, nil]
      def positive_tabindex_failure(element)
        value = attribute_value(element, "tabindex").to_s.strip
        return nil unless value.match?(/\A\d+\z/) && value.to_i.positive?

        "Positive tabindex (#{value}) on element at #{css_path(element)}"
      end
    end
  end
end
