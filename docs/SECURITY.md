# Security notes

## Threat model

`u742-capybara-a11y-matchers` is a pure Ruby library that reads Capybara nodes. It performs no network I/O, does not execute shell commands, does not evaluate code from input, and does not deserialize untrusted data.

### Defended

- **Supply chain**: the runtime dependency is Capybara only; `Gemfile.lock` is committed and installs are frozen; bundler-audit and OSV-Scanner inspect locked gems; Dependabot updates weekly; CI actions are pinned by commit SHA; workflow permissions are minimal; publishing requires MFA (`rubygems_mfa_required`).
- **Leaked secrets**: `.env` files and RubyGems credentials are not committed; gitleaks scans locally and in CI.
- **Insecure code**: RuboCop Security and Lint cops and Semgrep rules run in the gates; the code does not use `eval`, `send` with input-selected method names, unsafe `Marshal` or YAML loading, or disabled TLS verification.
- **Untrusted input**: matcher options are validated; an unknown rule passed to `be_accessible(except:)` raises `ArgumentError`. The matchers only read the Capybara DOM and build no shell command line.

### Not defended

- HTML parsing and selector behaviour are delegated to Capybara and the configured driver (`rack_test` in the tests); malformed HTML or driver behaviour is outside the library.
- External and `<style>` style sheets, JavaScript behaviour, and screen-reader output are not evaluated.
- The checks are not a security scanner and do not protect against a compromised dependency beyond the stated gates.
- Passing accessibility checks does not certify WCAG conformance.

## Publishing

Releases are git tags; publishing on RubyGems needs an account with MFA, whose credentials are never stored in the repository.

To report a vulnerability, open a private security advisory in the GitHub repository.
