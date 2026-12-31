# Architecture

## Purpose

The gem `u742-capybara-a11y-matchers` is a small, dependency-free Ruby library: Capybara matchers and RSpec checks for accessibility: names, labels, headings, landmarks, focus order and contrast, in pure Ruby

## Shape

```text
caller code --> require "trysac/capybara_a11y_matchers" (lib/trysac/capybara_a11y_matchers.rb)
                    |
                    +-- module Trysac::CapybaraA11yMatchers (lib/trysac/capybara_a11y_matchers/)
                          +-- modules with pure module functions; no I/O, no global mutable state
                          +-- @api private helpers (optional)
```

- **Public API**: every public module, class, constant and method under `lib/` that is not marked
  `@api private`. Private helpers may change without a major version.
- **Errors**: invalid input raises an `ArgumentError` subclass of the library (such as
  `BlankInputError`) documented with `@raise`. The library never prints, exits, monkey-patches
  core classes or changes global state.
- **Side effects**: none. If a feature needs I/O, accept an IO object, a string or a small duck
  type instead of opening files, and record the choice in an ADR.

## Quality contract

`scripts/check.rb` is the single definition of the gates; `fabrica.json` tells the factory and CI
how to run it. See [TESTING.md](TESTING.md).

## Decisions

Architecture decisions are recorded in [decisions/](decisions/) as numbered ADRs.
