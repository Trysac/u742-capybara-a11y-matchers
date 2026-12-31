# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # Checks heading order: levels may not skip when descending.
      # @param node [Capybara::Node::Base, Capybara::Node::Simple]
      # @return [Array<String>]
      def check_ordered_headings(node)
        headings = node.all("h1, h2, h3, h4, h5, h6", visible: false)
                       .select { |heading| visible_element?(heading) }
        check_heading_sequence(headings)
      end

      # @param headings [Array<Capybara::Node::Element>]
      # @return [Array<String>]
      def check_heading_sequence(headings)
        failures = []
        previous = nil
        headings.each do |heading|
          level = heading.tag_name[1..].to_i
          failures << heading_failure(heading, previous) if skipped_level?(level, previous)
          previous = level
        end
        failures
      end

      # @param level [Integer]
      # @param previous [Integer, nil]
      # @return [Boolean]
      def skipped_level?(level, previous)
        !previous.nil? && level > previous + 1
      end

      # @param heading [Capybara::Node::Element]
      # @param previous [Integer]
      # @return [String]
      def heading_failure(heading, previous)
        "#{heading.tag_name} after h#{previous}: #{heading.text.strip}"
      end
    end
  end
end
