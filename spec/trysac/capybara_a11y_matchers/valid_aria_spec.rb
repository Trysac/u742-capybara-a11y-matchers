# frozen_string_literal: true

require "spec_helper"

RSpec.describe "have_valid_aria matcher" do
  it "passes when ARIA is valid" do
    visit "/valid"
    expect(page).to have_valid_aria
  end

  it "fails for an invalid role" do
    node = Capybara.string(<<~HTML)
      <div role="buton">Bad role</div>
    HTML
    expect { expect(node).to have_valid_aria }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Invalid ARIA role: buton/
    )
  end

  it "fails for an invalid aria attribute" do
    node = Capybara.string(<<~HTML)
      <div aria-foo="bar">Bad attribute</div>
    HTML
    expect { expect(node).to have_valid_aria }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Invalid ARIA attribute: aria-foo/
    )
  end

  it "fails for an unresolved aria-labelledby reference" do
    node = Capybara.string(<<~HTML)
      <div aria-labelledby="x">Broken reference</div>
    HTML
    expect { expect(node).to have_valid_aria }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError,
      /ARIA reference does not resolve: aria-labelledby="x"/
    )
  end
end
