# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # Validates ARIA roles, attributes, and reference targets.
      # @param node [Capybara::Node::Base, Capybara::Node::Simple]
      # @return [Array<String>]
      def check_valid_aria(node)
        elements = node.all("*", visible: false).select { |element| visible_element?(element) }
        elements.flat_map { |element| aria_failures(element) }
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Array<String>]
      def aria_failures(element)
        role_failures(element) + attribute_failures(element)
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Array<String>]
      def role_failures(element)
        return [] unless attribute_present?(element, "role")

        role = attribute_value(element, "role").to_s.strip
        return [] if VALID_ARIA_ROLES.include?(role)

        ["Invalid ARIA role: #{role} at #{css_path(element)}"]
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Array<String>]
      def attribute_failures(element)
        attribute_names(element).grep(/\Aaria-/).flat_map do |name|
          attribute_failure_list(element, name)
        end
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param name [String]
      # @return [Array<String>]
      def attribute_failure_list(element, name)
        failures = []
        unless VALID_ARIA_ATTRIBUTES.include?(name)
          failures << "Invalid ARIA attribute: #{name} at #{css_path(element)}"
        end
        failures.concat(reference_failures(element, name))
        failures
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param name [String]
      # @return [Array<String>]
      def reference_failures(element, name)
        return [] unless %w[aria-labelledby aria-describedby].include?(name)

        ids = attribute_value(element, name).to_s.split(/\s+/)
        ids.reject(&:empty?).filter_map { |id| missing_reference(element, name, id) }
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param name [String]
      # @param id [String]
      # @return [String, nil]
      def missing_reference(element, name, id)
        return nil if find_by_id(element, id)

        "ARIA reference does not resolve: #{name}=\"#{id}\" at #{css_path(element)}"
      end
    end
  end
end
