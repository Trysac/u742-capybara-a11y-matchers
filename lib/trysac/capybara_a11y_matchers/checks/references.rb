# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param id [String]
      # @return [Capybara::Node::Element, nil]
      def find_by_id(element, id)
        document_root(element).all(:xpath, ".//*[@id=#{xpath_literal(id)}]", visible: false).first
      rescue StandardError
        nil
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param id [String]
      # @return [Array<Capybara::Node::Element>] every label for the id; HTML allows several
      def labels_for_id(element, id)
        document_root(element).all(:xpath, ".//label[@for=#{xpath_literal(id)}]", visible: false).to_a
      rescue StandardError
        []
      end

      # The nearest label element around the element, at any depth. A label whose `for` names another
      # field does not label this one.
      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Capybara::Node::Element, nil]
      def enclosing_label(element)
        label = ancestors_of(element).find { |ancestor| tag_name(ancestor) == "label" }
        return nil if label.nil?

        target = attribute_value(label, "for")
        label if target.nil? || target == attribute_value(element, "id")
      end

      # Quotes text for XPath 1.0, which has no escape character inside a literal.
      # @param text [String]
      # @return [String]
      def xpath_literal(text)
        return "'#{text}'" unless text.include?("'")

        parts = text.split("'", -1).map { |part| "'#{part}'" }
        "concat(#{parts.join(%q(, "'", ))})"
      end
    end
  end
end
