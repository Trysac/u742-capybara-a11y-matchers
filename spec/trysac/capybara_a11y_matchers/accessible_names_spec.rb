# frozen_string_literal: true

require "spec_helper"

RSpec.describe "have_accessible_names matcher" do
  it "passes when all elements have accessible names" do
    visit "/valid"
    expect(page).to have_accessible_names
  end

  it "fails for an empty button with the criterion and element path" do
    node = Capybara.string("<button></button>")
    expect { expect(node).to have_accessible_names }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /button has no accessible name \(WCAG 4\.1\.2\) at .*button/
    )
  end

  it "fails on a page with unnamed elements and reports them all" do
    visit "/invalid"
    expect { expect(page).to have_accessible_names }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError,
      /button has no accessible name \(WCAG 4\.1\.2\).*a has no accessible name \(WCAG 4\.1\.2\)/m
    )
  end
end
