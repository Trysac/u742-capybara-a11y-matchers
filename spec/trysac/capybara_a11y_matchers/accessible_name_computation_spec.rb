# frozen_string_literal: true

require "spec_helper"

RSpec.describe "Accessible name computation" do
  let(:checks) { CapybaraA11yMatchers::Checks }

  let(:name_cases) do
    [
      { html: "<span id='l'>From label</span><button aria-labelledby='l' aria-label='Aria'>Text</button>",
        selector: "button", expected: "From label" },
      { html: "<button aria-label='Close'>X</button>", selector: "button", expected: "Close" },
      { html: "<label for='email'>Email</label><input id='email'>", selector: "#email", expected: "Email" },
      { html: "<label>Name <input></label>", selector: "input", expected: "Name" },
      { html: "<label>Action <button>Go</button></label>", selector: "button", expected: "Action" },
      { html: "<img src='/x.png' alt='Logo'>", selector: "img", expected: "Logo" },
      { html: "<button>Save</button>", selector: "button", expected: "Save" },
      { html: "<a href='/home'>Home</a>", selector: "a", expected: "Home" },
      { html: "<span id='a'>First</span><span id='b'>Second</span>" \
              "<button aria-labelledby='a b'>Fallback</button>",
        selector: "button", expected: "First Second" },
      { html: "<label for='f'>Field label</label><input id='f' aria-labelledby='ref'>" \
              "<span id='ref'>Referenced</span>",
        selector: "#f", expected: "Referenced" },
      { html: "<label for='g'>Field label</label><input id='g' aria-label='Aria label'>",
        selector: "#g", expected: "Aria label" },
      { html: "<label for='t'>Notes</label><textarea id='t'>Text</textarea>",
        selector: "#t", expected: "Notes" },
      { html: "<label>Bio <textarea></textarea></label>", selector: "textarea", expected: "Bio" },
      { html: "<select aria-label='Country'><option>France</option></select>",
        selector: "select", expected: "Country" },
      { html: "<img src='/x.png' alt='Alt' aria-label='Aria alt'>", selector: "img", expected: "Aria alt" }
    ]
  end

  it "follows the priority order across 15 cases" do
    expect(name_cases.size).to eq(15)
    name_cases.each do |test_case|
      element = Capybara.string(test_case[:html]).find(test_case[:selector])
      expect(checks.accessible_name(element)).to eq(test_case[:expected])
    end
  end

  it "uses aria-labelledby first" do
    html = "<span id='lbl'>Labelled by</span><button aria-labelledby='lbl'>Fallback</button>"
    expect(checks.accessible_name(Capybara.string(html).find("button"))).to eq("Labelled by")
  end

  it "uses aria-label second" do
    html = "<button aria-label='Aria label'>Fallback</button>"
    expect(checks.accessible_name(Capybara.string(html).find("button"))).to eq("Aria label")
  end

  it "uses the associated label third" do
    html = "<label for='b3'>Label for</label><button id='b3'>Fallback</button>"
    expect(checks.accessible_name(Capybara.string(html).find("#b3"))).to eq("Label for")
  end

  it "uses an enclosing label fourth" do
    html = "<label>Enclosing <input></label>"
    expect(checks.accessible_name(Capybara.string(html).find("input"))).to eq("Enclosing")
  end

  it "uses alt for images" do
    html = "<img alt='Alt text'>"
    expect(checks.accessible_name(Capybara.string(html).find("img"))).to eq("Alt text")
  end

  it "falls back to content" do
    html = "<button>Content text</button>"
    expect(checks.accessible_name(Capybara.string(html).find("button"))).to eq("Content text")
  end

  it "finds the label at any depth, joins several labels and copes with quotes in ids" do
    {
      "<label>Name <span><input></span></label>" => "Name",
      "<label for='a'>First</label><label for='a'>Second</label><input id='a'>" => "First Second",
      %q(<label for="it's">Quoted</label><input id="it's">) => "Quoted",
      %q(<span id="it's">Referenced</span><input aria-labelledby="it's">) => "Referenced"
    }.each do |html, expected|
      expect(checks.accessible_name(Capybara.string(html).find("input"))).to eq(expected)
    end
  end
end
