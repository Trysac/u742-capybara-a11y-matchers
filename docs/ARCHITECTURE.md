# Architecture

## Overview

`capybara-a11y-matchers` is a Ruby gem that provides Capybara matchers for accessibility checks that can be performed on static HTML, without a browser or JavaScript. It is designed to work with the `rack_test` driver and Capybara's node API.

## Design

- **Checks Module**: `Trysac::CapybaraA11yMatchers::Checks` contains the individual check methods. Each method accepts a Capybara node (page or element) and returns an array of failure strings. The checks only read the DOM via Capybara and do not mutate state.
- **RSpec Matchers**: `Trysac::CapybaraA11yMatchers::RSpec` defines matchers that call the corresponding check method and provide pass/fail logic with failure messages. The matchers are built using `RSpec::Matchers.define` and can be used with `expect(...).to` and negated forms.
- **Audit**: `Trysac::CapybaraA11yMatchers.audit` runs the checks, except those excluded, and returns an `AuditResult` with the failures for programmatic access.
- **Dependencies**: The gem depends on Capybara (`>=3.40,<4`) for DOM querying. `rack-test` (`>=2.2,<3`) is a development dependency. No other runtime dependencies are required.

## Hidden Element Filtering

Elements that are `hidden`, have `aria-hidden="true"`, or have inline `display: none` are ignored by all checks. The check also examines ancestors so that an element is not considered visible when a parent is hidden.

## Accessible Name Computation

For elements that require an accessible name, the computation follows this order:

1. `aria-labelledby`
2. `aria-label`
3. Associated `<label>` (via the `for` attribute or an enclosing label) or `alt` for images
4. Text content

## Contrast

The contrast check uses inline `style` attributes to extract `color` and `background-color`. It parses hex and `rgb()`/`rgba()` color values, computes relative luminance per WCAG 2.0, and checks against a threshold of 4.5 for normal text. If both colours are not specified inline, the check fails with `not checked`.

## Future Enhancements

- Support for the large-text contrast threshold (3.0).
- Evaluation of external style sheets using a browser or CSS parser.
- Additional landmark roles.
- More ARIA validation rules.
