# u742-capybara-a11y-matchers

Capybara matchers and RSpec checks for accessibility: names, labels, headings, landmarks, focus order and contrast, in pure Ruby.

[![CI](https://github.com/Trysac/u742-capybara-a11y-matchers/actions/workflows/ci.yml/badge.svg)](https://github.com/Trysac/u742-capybara-a11y-matchers/actions/workflows/ci.yml)
![License](https://img.shields.io/badge/license-MIT-blue.svg)

## Installation

The package is not published to a registry; install it from the repository. Add this line to your application's Gemfile:

```ruby
gem "u742-capybara-a11y-matchers", git: "https://github.com/Trysac/u742-capybara-a11y-matchers.git"
```

And then execute:

```bash
bundle install
```

## Usage

Include the matchers in your RSpec configuration:

```ruby
require "trysac/capybara_a11y_matchers"

RSpec.configure do |config|
  config.include Trysac::CapybaraA11yMatchers::RSpec
end

visit "/"
expect(page).to be_accessible(except: [:contrast])
```

The matchers work with `within` scoping and with `Capybara.string` nodes:

```ruby
within("#form") do
  expect(page).to be_accessible
end

node = Capybara.string("<button>Click</button>")
expect(node).to have_accessible_names
```

`be_accessible` runs every check and reports all failures, not only the first. Pass `except:` to skip named rules; an unknown rule raises `ArgumentError`. The programmatic entry point `Trysac::CapybaraA11yMatchers.audit` runs the same checks except the excluded rules and returns an `AuditResult` with the failures.

## Supported Checks

| Check | Description | WCAG Criterion | Coverage |
|-------|-------------|----------------|----------|
| `have_accessible_names` | Elements that need names have non-empty accessible names | 4.1.2 | Full |
| `have_labelled_fields` | Form fields have labels (`label`, `aria-label`); a placeholder alone is not sufficient | 3.3.2 | Full |
| `have_ordered_headings` | Heading levels do not skip when descending | 1.3.1 | Full |
| `have_landmarks(role)` | Exactly one visible landmark of the given role | 1.3.1 | Full (`main` only) |
| `have_valid_aria` | ARIA roles and attributes are valid | 4.1.2 | Full |
| `have_unique_ids` | IDs are unique | 4.1.2 | Full |
| `have_contrast` | Text contrast from inline styles meets WCAG AA (4.5:1 normal text) | 1.4.3 | Partial (inline colors only) |
| `have_no_positive_tabindex` | No positive tabindex values | 2.4.3 | Full |
| `be_accessible` | Runs all checks except the named `except:` rules | - | Combined |

## Limitations

- **Contrast**: only elements with both `color` and `background-color` specified inline are checked. If either is missing, the check fails with `not checked` rather than passing silently. The threshold is 4.5:1 for normal text.
- **Style sheets**: external and `<style>` styles are not evaluated; only inline styles are considered.
- **Landmarks**: `have_landmarks` supports the `main` role.
- **JavaScript behaviour**: dynamic changes are not evaluated.
- **Screen readers**: screen-reader output is not tested.
- **Certification**: passing these checks is necessary but not sufficient for accessibility; it does not certify WCAG conformance.
- **Security notes**: see [docs/SECURITY.md](docs/SECURITY.md).

## How to Verify

```bash
git clone https://github.com/Trysac/u742-capybara-a11y-matchers.git
cd u742-capybara-a11y-matchers
bundle install
bundle exec rspec
ruby scripts/check.rb
```

All tests should pass.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Run `bundle exec rspec` for the specs and `ruby scripts/check.rb` for every gate. You can also run `bin/console` for an interactive prompt.

Bug reports and pull requests are welcome on GitHub at https://github.com/Trysac/u742-capybara-a11y-matchers.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
