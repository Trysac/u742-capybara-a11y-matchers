# frozen_string_literal: true

require "spec_helper"

RSpec.describe "be_accessible matcher" do
  it "passes when all checks pass" do
    visit "/valid"
    expect(page).to be_accessible
  end

  it "fails and reports all failures" do
    visit "/invalid"
    pattern = Regexp.new("button has no accessible name.*Field has no associated label.*h4 after h2.*" \
                         "Expected 1 visible main landmark.*Invalid ARIA role.*Duplicate id.*" \
                         "Contrast ratio.*Positive tabindex", Regexp::MULTILINE)
    expect { expect(page).to be_accessible }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, pattern
    )
  end

  it "accepts except option to skip checks" do
    node = Capybara.string(<<~HTML)
      <main><p style="color: #777777; background-color: #ffffff;">Bad contrast</p></main>
    HTML
    expect(node).not_to be_accessible
    expect(node).to be_accessible(except: [:contrast])
  end

  it "raises ArgumentError for unknown rule in except" do
    node = Capybara.string("<main></main>")
    expect do
      expect(node).to be_accessible(except: [:unknown])
    end.to raise_error(ArgumentError, /Unknown rule/)
  end
end
