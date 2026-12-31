# Testing

## Running

```sh
bundle exec rspec
ruby scripts/check.rb
```

## Policy

- Specs use real Capybara with the `rack_test` driver on a small Rack application with six pages: three correct and three wrong.
- The suite uses no network and no remote service.
- Specs assert observable failures, including messages and element CSS paths where the matcher reports them.
- Specs are deterministic and do not depend on order.

## Tiers

The suite runs locally with `bundle exec rspec` and in CI through `ruby scripts/check.rb`. It needs no external tool, download, network, or remote service.

## Layout

Specs live in `spec/trysac/capybara_a11y_matchers/`, mirroring `lib/`, and start with `require "spec_helper"`. The `rack_test` application with six pages is defined in the specs.

The existing specs cover:

- `have_accessible_names`: a table of 15 cases for the accessible-name order (`aria-labelledby`, `aria-label`, own label or `alt`, content), plus nested, repeated and quoted-id labels; an empty `<button>` fails with `button has no accessible name (WCAG 4.1.2)` and the element's CSS path.
- `have_labelled_fields`: eight specs covering `label for`, several labels for one field, an id with quotes, an enclosing `label` at any depth, refusal of an enclosing `label` for another field, `aria-label`, and refusal of `placeholder` alone.
- `have_ordered_headings`: fails when `h2` is followed by `h4` with `h4 after h2: Prices`; accepts `h4` followed by `h2`.
- `have_landmarks(:main)`: fails with 0 or 2 visible `main` elements.
- `have_valid_aria`: fails for `role="buton"`, `aria-foo`, and `aria-labelledby="x"` with no element `x`, each with its message.
- `have_unique_ids`: reports the repeated id and count, for example `email (2)`.
- `have_contrast`: `#777777` on `#ffffff` gives `4.48` and fails at `4.5`; `#767676` gives `4.54` and passes; with no inline colours it says `not checked` and does not pass silently.
- `have_no_positive_tabindex`: fails for `tabindex="3"`; accepts `0` and `-1`.
- Hidden-element filtering: three specs cover `hidden`, `aria-hidden="true"`, and inline `display: none`.
- `be_accessible`: joins all rules, reports all failures rather than only the first, accepts `except: [:contrast]`, and raises `ArgumentError` for an unknown rule.
- Integration: matchers work inside `within('#form')` and on `Capybara.string(html)`; the negated form has its own message. The spec is named `matchers work inside within and on a string`.
