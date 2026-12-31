# frozen_string_literal: true

require "spec_helper"

RSpec.describe "have_labelled_fields matcher" do
  it "accepts a label element pointing at the field with for" do
    node = Capybara.string('<label for="a">Label for</label><input id="a">')
    expect(node).to have_labelled_fields
  end

  it "accepts an enclosing label element" do
    node = Capybara.string("<label>Enclosing <input></label>")
    expect(node).to have_labelled_fields
  end

  it "accepts an enclosing label that is not the direct parent" do
    node = Capybara.string("<label>Enclosing <span><b><input></b></span></label>")
    expect(node).to have_labelled_fields
  end

  it "refuses an enclosing label that names another field" do
    node = Capybara.string('<label for="other">Other <input id="a"></label>')
    expect(node).not_to have_labelled_fields
  end

  it "accepts several labels for one field" do
    node = Capybara.string('<label for="a">First</label><label for="a">Second</label><input id="a">')
    expect(node).to have_labelled_fields
  end

  it "accepts a label for an id with quotes" do
    node = Capybara.string(%q(<label for="it's">Label</label><input id="it's">))
    expect(node).to have_labelled_fields
  end

  it "accepts an aria-label on the field" do
    node = Capybara.string('<input aria-label="Aria label">')
    expect(node).to have_labelled_fields
  end

  it "refuses a placeholder alone as a label" do
    node = Capybara.string('<input placeholder="Placeholder only">')
    expect { expect(node).to have_labelled_fields }.to raise_error(
      RSpec::Expectations::ExpectationNotMetError, /Field has no associated label/
    )
  end
end
