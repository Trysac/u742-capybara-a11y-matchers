# frozen_string_literal: true

require "spec_helper"

RSpec.describe "have_ordered_headings matcher" do
  it "passes when heading levels do not skip" do
    visit "/valid"
    expect(page).to have_ordered_headings
  end

  it "fails when h2 is followed by h4" do
    visit "/headings"
    expect { expect(page).to have_ordered_headings }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /h4 after h2: H4/
    )
  end

  it "reports the skipped heading with its text" do
    node = Capybara.string("<h2>Subheading</h2><h4>Prices</h4>")
    expect { expect(node).to have_ordered_headings }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /h4 after h2: Prices/
    )
  end

  it "accepts going from h4 back to h2" do
    node = Capybara.string("<h4>H4</h4><h2>H2</h2>")
    expect(node).to have_ordered_headings
  end
end
