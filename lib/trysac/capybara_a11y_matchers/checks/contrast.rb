# frozen_string_literal: true

module Trysac
  # Namespace for the Trysac libraries.
  module CapybaraA11yMatchers
    # Individual accessibility checks.
    module Checks
      module_function

      # Checks that text elements have sufficient contrast (based on inline styles).
      # @param node [Capybara::Node::Base, Capybara::Node::Simple]
      # @return [Array<String>]
      def check_contrast(node)
        styled = styled_text_elements(node)
        return ["Contrast not checked for element"] if styled.empty?

        styled.flat_map { |element, style| contrast_failures(element, style) }
      end

      # @param node [Capybara::Node::Base, Capybara::Node::Simple]
      # @return [Array<Array>]
      def styled_text_elements(node)
        elements = node.all("*", visible: false).select { |element| visible_element?(element) }
        elements.filter_map do |element|
          style = inline_style_hash(element)
          next unless text_with_inline_colour?(element, style)

          [element, style]
        end
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param style [Hash]
      # @return [Boolean]
      def text_with_inline_colour?(element, style)
        !element.text.strip.empty? && (style.key?("color") || style.key?("background-color"))
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param style [Hash]
      # @return [Array<String>]
      def contrast_failures(element, style)
        color = style["color"]
        background = style["background-color"]

        return [not_checked_failure(element)] unless color && background

        failure = contrast_failure(element, color, background)
        failure ? [failure] : []
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @param color [String]
      # @param background [String]
      # @return [String, nil]
      def contrast_failure(element, color, background)
        ratio = contrast_ratio(parse_color(color), parse_color(background))
        return nil if ratio >= 4.5

        "Contrast ratio #{format("%.2f", ratio)} is below 4.5 at #{css_path(element)}"
      rescue ArgumentError
        not_checked_failure(element)
      end

      # @param element [Capybara::Node::Element, Capybara::Node::Simple]
      # @return [String]
      def not_checked_failure(element)
        "Contrast not checked for element at #{css_path(element)}"
      end

      # Parses a CSS color value (hex or rgb/rgba) into [r, g, b].
      # @param value [String]
      # @return [Array<Integer>]
      def parse_color(value)
        colour = value.strip.downcase
        return parse_hex_color(colour) if colour.start_with?("#")
        return parse_rgb_color(colour) if colour.match?(/\Argba?\(/)

        raise ArgumentError, "Unsupported color format: #{value}"
      end

      # @param colour [String]
      # @return [Array<Integer>]
      def parse_hex_color(colour)
        hex = colour.delete_prefix("#")
        return expand_short_hex(hex) if hex.match?(/\A[0-9a-f]{3}\z/)
        return long_hex(hex) if hex.match?(/\A[0-9a-f]{6}\z/)

        raise ArgumentError, "Unsupported color format: #{colour}"
      end

      # @param hex [String]
      # @return [Array<Integer>]
      def expand_short_hex(hex)
        hex.chars.map { |digit| (digit * 2).to_i(16) }
      end

      # @param hex [String]
      # @return [Array<Integer>]
      def long_hex(hex)
        [hex[0, 2], hex[2, 2], hex[4, 2]].map { |pair| pair.to_i(16) }
      end

      # @param colour [String]
      # @return [Array<Integer>]
      def parse_rgb_color(colour)
        match = colour.match(/\Argba?\((\d+),\s*(\d+),\s*(\d+)(?:,\s*[\d.]+)?\)\z/)
        raise ArgumentError, "Unsupported color format: #{colour}" unless match

        match.captures.map(&:to_i)
      end

      # Computes contrast ratio between two colors (each [r, g, b]).
      # @param first [Array<Integer>]
      # @param second [Array<Integer>]
      # @return [Float]
      def contrast_ratio(first, second)
        luminances = [first, second].map { |rgb| relative_luminance(rgb) }
        light, dark = luminances.minmax.reverse
        (light + 0.05) / (dark + 0.05)
      end

      # Calculates relative luminance per WCAG.
      # @param rgb [Array<Integer>]
      # @return [Float]
      def relative_luminance(rgb)
        red, green, blue = rgb.map { |channel| linear_channel(channel) }
        (0.2126 * red) + (0.7152 * green) + (0.0722 * blue)
      end

      # @param channel [Integer]
      # @return [Float]
      def linear_channel(channel)
        value = channel / 255.0
        value <= 0.03928 ? value / 12.92 : ((value + 0.055) / 1.055)**2.4
      end
    end
  end
end
