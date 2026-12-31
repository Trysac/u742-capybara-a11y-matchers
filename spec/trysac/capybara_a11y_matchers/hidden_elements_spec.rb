# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Hidden elements are excluded" do
  it "leaves out elements with hidden from accessible names" do
    node = Capybara.string("<button hidden></button><button>Visible</button>")
    expect(node).to have_accessible_names
  end

  it "leaves out elements with aria-hidden from accessible names" do
    node = Capybara.string(<<~HTML)
      <button aria-hidden="true"></button><button>Visible</button>
    HTML
    expect(node).to have_accessible_names
  end

  it "leaves out elements with inline display none from accessible names" do
    node = Capybara.string(<<~HTML)
      <button style="display: none;"></button><button>Visible</button>
    HTML
    expect(node).to have_accessible_names
  end
end
