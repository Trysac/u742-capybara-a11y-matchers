# frozen_string_literal: true

require "spec_helper"

RSpec.describe "have_landmarks matcher" do
  it "passes when exactly one main landmark is present" do
    visit "/valid"
    expect(page).to have_landmarks(:main)
  end

  it "fails when zero main landmarks" do
    visit "/empty"
    expect { expect(page).to have_landmarks(:main) }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Expected 1 visible main landmark, found 0/
    )
  end

  it "fails when two main landmarks" do
    visit "/invalid"
    expect { expect(page).to have_landmarks(:main) }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Expected 1 visible main landmark, found 2/
    )
  end
end
