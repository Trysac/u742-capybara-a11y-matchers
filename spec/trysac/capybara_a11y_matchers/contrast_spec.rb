# frozen_string_literal: true

require "spec_helper"

RSpec.describe "have_contrast matcher" do
  let(:checks) { CapybaraA11yMatchers::Checks }

  it "passes when contrast is sufficient (based on inline colors)" do
    visit "/valid"
    expect(page).to have_contrast
  end

  it "fails when contrast is insufficient" do
    visit "/invalid"
    expect { expect(page).to have_contrast }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Contrast ratio 4\.48 is below 4\.5/
    )
  end

  it "computes ratio #777777 on #ffffff as 4.48" do
    expect(checks.contrast_ratio(checks.parse_color("#777777"),
                                 checks.parse_color("#ffffff"))).to be_within(0.01).of(4.48)
  end

  it "computes ratio #767676 on #ffffff as 4.54" do
    expect(checks.contrast_ratio(checks.parse_color("#767676"),
                                 checks.parse_color("#ffffff"))).to be_within(0.01).of(4.54)
  end

  it "parses short hex and rgb colors" do
    expect(checks.parse_color("#fff")).to eq([255, 255, 255])
    expect(checks.parse_color("rgb(119, 119, 119)")).to eq([119, 119, 119])
  end

  it "fails with not checked when no inline colors" do
    node = Capybara.string("<p>No colors</p>")
    expect { expect(node).to have_contrast }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Contrast not checked for element/
    )
  end
end
