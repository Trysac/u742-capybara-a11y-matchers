# frozen_string_literal: true

require "spec_helper"

RSpec.describe "have_unique_ids matcher" do
  it "passes when all IDs are unique" do
    visit "/valid"
    expect(page).to have_unique_ids
  end

  it "fails for duplicate IDs" do
    visit "/invalid"
    expect { expect(page).to have_unique_ids }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Duplicate id: email \(2\)/
    )
  end
end
