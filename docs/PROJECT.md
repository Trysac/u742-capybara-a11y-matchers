# Project record

## Objective

Provide Capybara matchers and RSpec checks for accessibility that work with the `rack_test` driver: accessible names, labels, heading order, landmarks, valid ARIA, unique IDs, inline-style contrast, positive tabindex, and a combined `be_accessible` matcher. Failures explain which rule failed, on which element, and how to fix it, in pure Ruby.

## Scope

- In scope: the public API documented in [README.md](../README.md): `Trysac::CapybaraA11yMatchers::RSpec`, one matcher per rule, `Trysac::CapybaraA11yMatchers.audit`, and their documented errors and limits.
- In scope: tests with real Capybara and the `rack_test` driver on a small Rack application with six pages, three correct and three wrong.
- Out of scope: evaluation of external or `<style>` style sheets, JavaScript behaviour, screen-reader output, and full WCAG certification.
- Out of scope: registry publication; installation is from the repository.

## Timeline

| Date | Event                                                 |
| ---- | ----------------------------------------------------- |
| 2026 | Repository created from the factory utility template. |

## Effort metrics

Measured values only; a value that has not been measured stays "pending measurement".

| Metric                  | Value               |
| ----------------------- | ------------------- |
| Tokens (input / output) | 3184239 / 223666    |
| Hours (human)           | pending measurement |
| Cost (USD)              | 0.2563              |
