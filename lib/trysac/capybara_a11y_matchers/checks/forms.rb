# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # Checks that form fields have associated labels.
      # @param node [Capybara::Node::Base, Capybara::Node::Simple]
      # @return [Array<String>]
      def check_labelled_fields(node)
        fields = node.all(LABEL_REQUIRED_FIELDS, visible: false)
        fields.select { |field| visible_element?(field) }
              .reject { |field| label?(field) }
              .map { |field| "Field has no associated label at #{css_path(field)}" }
      end

      # @param field [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Boolean]
      def label?(field)
        return true if aria_label_present?(field)
        return true if id_label_present?(field)

        enclosing_label?(field)
      end

      # @param field [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Boolean]
      def aria_label_present?(field)
        %w[aria-label aria-labelledby].any? { |name| !attribute_value(field, name).to_s.strip.empty? }
      end

      # @param field [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Boolean]
      def id_label_present?(field)
        id = attribute_value(field, "id").to_s
        return false if id.empty?

        labels_for_id(field, id).any?
      end

      # @param field [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Boolean]
      def enclosing_label?(field)
        !enclosing_label(field).nil?
      end
    end
  end
end
