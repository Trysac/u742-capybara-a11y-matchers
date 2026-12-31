# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # Determines if an element is visible according to the hiding rules.
      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Boolean]
      def visible_element?(element)
        return false if hidden_by_markup?(element)

        ancestors_of(element).none? { |ancestor| hidden_by_markup?(ancestor) }
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Boolean]
      def hidden_by_markup?(element)
        return true if attribute_present?(element, "hidden")
        return true if attribute_value(element, "aria-hidden") == "true"

        inline_style_hash(element)["display"] == "none"
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param name [String]
      # @return [Boolean]
      def attribute_present?(element, name)
        !attribute_value(element, name).nil?
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param name [String]
      # @return [String, nil]
      def attribute_value(element, name)
        element[name]
      rescue StandardError
        nil
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Array<Capybara::Node::Element>]
      def ancestors_of(element)
        result = []
        current = element
        while (parent = parent_of(current))
          result << parent
          current = parent
        end
        result
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Capybara::Node::Element, nil]
      def parent_of(element)
        return nil if tag_name(element) == "html"

        element.find(:xpath, "..", visible: false)
      rescue StandardError
        nil
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String, nil]
      def tag_name(element)
        element.tag_name
      rescue StandardError
        nil
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Capybara::Node::Element, Capybara::Node::Simple]
      def document_root(element)
        root = element
        loop do
          parent = parent_of(root)
          break if parent.nil?

          root = parent
        end
        root
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Hash{String => String}]
      def inline_style_hash(element)
        attribute_value(element, "style").to_s.split(";").each_with_object({}) do |declaration, hash|
          property, value = declaration.split(":", 2)
          next unless property && value

          hash[property.strip.downcase] = value.strip
        end
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Array<String>]
      def attribute_names(element)
        native = element.native
        return [] unless native.respond_to?(:attributes)

        native.attributes.keys.map(&:to_s)
      rescue StandardError
        []
      end

      # @param first [Capybara::Node::Element, Capybara::Node::Simple]
      # @param second [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Boolean]
      def same_node?(first, second)
        first.native == second.native
      rescue StandardError
        false
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Integer, nil]
      def css_index(element)
        parent = parent_of(element)
        siblings = parent ? parent.all(:xpath, "./*", visible: false) : []
        index = siblings.index { |sibling| same_node?(sibling, element) }
        index ? index + 1 : nil
      rescue StandardError
        nil
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String]
      def css_path(element)
        parts = []
        current = element
        while current
          parts.unshift(segment_for(current))
          current = parent_of(current)
        end
        parts.join(" > ")
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String]
      def segment_for(element)
        id = attribute_value(element, "id").to_s
        tag = tag_name(element).to_s
        return "#{tag}##{id}" unless id.empty?

        index = css_index(element)
        index ? "#{tag}:nth-child(#{index})" : tag
      end
    end
  end
end
