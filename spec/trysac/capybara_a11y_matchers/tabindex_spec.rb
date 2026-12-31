# frozen_string_literal: true

require "spec_helper"

RSpec.describe "have_no_positive_tabindex matcher" do
  it "passes when there are no positive tabindex" do
    visit "/valid"
    expect(page).to have_no_positive_tabindex
  end

  it "fails for positive tabindex" do
    visit "/invalid"
    expect { expect(page).to have_no_positive_tabindex }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Positive tabindex \(3\) on element/
    )
  end

  it "fails for a positive tabindex in markup" do
    node = Capybara.string(<<~HTML)
      <div tabindex="3">Positive</div>
    HTML
    expect { expect(node).to have_no_positive_tabindex }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Positive tabindex \(3\) on element/
    )
  end

  it "accepts tabindex 0 and -1" do
    node = Capybara.string(<<~HTML)
      <div tabindex="0">Zero</div><div tabindex="-1">Negative</div>
    HTML
    expect(node).to have_no_positive_tabindex
  end
end
