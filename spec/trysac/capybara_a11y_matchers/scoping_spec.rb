# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Scoping behavior" do
  it "uses the rack_test driver" do
    expect(Capybara.current_driver).to eq(:rack_test)
  end

  it "matchers work inside within and on a string" do
    visit "/scoping"
    within("#form") do
      expect(page).to have_accessible_names
      expect(page).to have_labelled_fields
    end
    node = Capybara.string("<main><button>Click</button></main>")
    expect(node).to have_landmarks(:main)
  end

  it "runs the remaining matchers with Capybara.string" do
    node = Capybara.string(<<~HTML)
      <main><a href="/">Home</a><p style="color: #767676; background-color: #ffffff;">Good</p></main>
    HTML
    expect(node).to have_no_positive_tabindex
    expect(node).to have_unique_ids
    expect(node).to be_accessible
  end

  it "has its own message when negated" do
    visit "/valid"
    expect { expect(page).not_to have_accessible_names }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Expected accessibility failures/
    )
  end
end
