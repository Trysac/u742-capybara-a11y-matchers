# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # Checks that all IDs are unique.
      # @param node [Capybara::Node::Base, Capybara::Node::Simple]
      # @return [Array<String>]
      def check_unique_ids(node)
        ids = node.all("[id]", visible: false)
                  .select { |element| visible_element?(element) }
                  .map { |element| attribute_value(element, "id").to_s }
                  .tally
        ids.filter_map do |id, count|
          "Duplicate id: #{id} (#{count})" if count > 1
        end
      end
    end
  end
end
