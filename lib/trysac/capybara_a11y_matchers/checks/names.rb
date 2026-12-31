# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # Checks that elements requiring accessible names have non-empty names.
      # @param node [Capybara::Node::Base, Capybara::Node::Simple]
      # @return [Array<String>]
      def check_accessible_names(node)
        elements = node.all(ACCESSIBLE_NAME_ELEMENTS, visible: false)
        elements.select { |element| visible_element?(element) }
                .filter_map { |element| accessible_name_failure(element) }
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String, nil]
      def accessible_name_failure(element)
        return unless accessible_name(element).strip.empty?

        "#{element.tag_name} has no accessible name (WCAG 4.1.2) at #{css_path(element)}"
      end

      # Computes the accessible name according to the priority list.
      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String]
      def accessible_name(element)
        sources = [labelledby_name(element), aria_label_name(element),
                   label_name(element), alt_name(element)]
        sources.compact.find { |name| !name.strip.empty? } || element.text.strip
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String, nil]
      def labelledby_name(element)
        return nil unless attribute_present?(element, "aria-labelledby")

        ids = attribute_value(element, "aria-labelledby").to_s.split(/\s+/)
        text = ids.filter_map { |id| name_of_id(element, id) }.join(" ").strip
        text.empty? ? nil : text
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param id [String]
      # @return [String, nil]
      def name_of_id(element, id)
        text = find_by_id(element, id)&.text&.strip
        text.nil? || text.empty? ? nil : text
      rescue StandardError
        nil
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String, nil]
      def aria_label_name(element)
        return nil unless attribute_present?(element, "aria-label")

        text = attribute_value(element, "aria-label").to_s.strip
        text.empty? ? nil : text
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String, nil]
      def label_name(element)
        return nil unless labelable?(element)

        associated_label_text(element)
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [Boolean]
      def labelable?(element)
        %w[button input meter output progress select textarea].include?(element.tag_name)
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String, nil]
      def alt_name(element)
        return nil unless element.tag_name == "img" && attribute_present?(element, "alt")

        text = attribute_value(element, "alt").to_s.strip
        text.empty? ? nil : text
      end

      # @param field [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String, nil]
      def associated_label_text(field)
        id = attribute_value(field, "id").to_s
        labels = id.empty? ? [] : labels_for_id(field, id)
        text = labels.map { |label| label.text.strip }.reject(&:empty?).join(" ")

        text.empty? ? enclosing_label_text(field) : text
      end

      # @param field [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String, nil]
      def enclosing_label_text(field)
        label = enclosing_label(field)
        return nil if label.nil?

        text = label_text_without_element(label, field)
        text.empty? ? nil : text
      end

      # @param label [Capybara::Node::Element, Capybara::Node::Simple]
      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String]
      def label_text_without_element(label, element)
        text = label.text.strip
        own = element.text.strip
        return text if own.empty?

        text.sub(own, "").strip
      end
    end
  end
end
