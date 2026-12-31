# Use Capybara node API instead of parsing HTML directly

Status: accepted (generated, pending human review)

## Context

The matchers need to inspect the DOM of a page rendered by Capybara. Parsing HTML with an external library like Nokogiri would add a duplicate parsing step and increase dependencies.

## Decision

We rely on Capybara's `all`, `find`, and attribute methods (`node['attr']`) to query the DOM. Capybara already parses the HTML using Nokogiri internally, so we leverage that. This keeps the gem lightweight and ensures compatibility with all Capybara drivers.

## Consequences

The matchers can only run within a Capybara session or on a Capybara::Node::Simple (from `Capybara.string`). They cannot be used on arbitrary HTML strings without Capybara. The implementation is limited to what Capybara's node API exposes.
