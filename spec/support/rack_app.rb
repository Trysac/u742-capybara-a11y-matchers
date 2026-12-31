# frozen_string_literal: true

# Small Rack application with six pages used by the specs.
class RackApp
  VALID_PAGE = <<~HTML
    <html><body>
      <h1>Main Title</h1>
      <button>Click me</button>
      <a href="/">Home</a>
      <label for="email">Email</label>
      <input type="text" id="email">
      <main>Content</main>
      <p style="color: #767676; background-color: #ffffff;">Good contrast</p>
    </body></html>
  HTML

  INVALID_PAGE = <<~HTML
    <html><body>
      <h1>Missing button name</h1>
      <button></button>
      <a href="/"></a>
      <label for="name">Name</label>
      <input type="text" id="name">
      <input type="text" placeholder="No label">
      <h2>Subheading</h2>
      <h4>Prices</h4>
      <main>First main</main>
      <main>Second main</main>
      <div role="buton">Bad role</div>
      <div aria-foo="bar">Bad attribute</div>
      <div aria-labelledby="missing">Broken reference</div>
      <div id="email">First email</div>
      <div id="email">Second email</div>
      <p style="color: #777777; background-color: #ffffff;">Bad contrast</p>
      <p style="color: #767676; background-color: #ffffff;">Good contrast</p>
      <div tabindex="3">Positive tabindex</div>
      <div tabindex="0">Zero tabindex</div>
      <div tabindex="-1">Negative tabindex</div>
      <p style="color: red;">Missing background</p>
    </body></html>
  HTML

  HIDDEN_PAGE = <<~HTML
    <html><body>
      <button hidden>Hidden button</button>
      <button aria-hidden="true">Aria hidden button</button>
      <button style="display: none;">Display none button</button>
      <button>Visible button</button>
    </body></html>
  HTML

  SCOPING_PAGE = <<~HTML
    <html><body>
      <div id="outside">
        <button>Outside button</button>
      </div>
      <main>
        <form id="form">
          <button>Inside button</button>
          <label for="inside-field">Inside label</label>
          <input type="text" id="inside-field">
          <p style="color: #767676; background-color: #ffffff;">Good contrast</p>
        </form>
      </main>
    </body></html>
  HTML

  HEADINGS_PAGE = <<~HTML
    <html><body>
      <h1>H1</h1>
      <h2>H2</h2>
      <h4>H4</h4>
      <h2>H2 again</h2>
    </body></html>
  HTML

  EMPTY_PAGE = "<html><body></body></html>"

  PAGES = {
    "/valid" => VALID_PAGE,
    "/invalid" => INVALID_PAGE,
    "/hidden" => HIDDEN_PAGE,
    "/scoping" => SCOPING_PAGE,
    "/headings" => HEADINGS_PAGE,
    "/empty" => EMPTY_PAGE
  }.freeze

  def self.call(env)
    body = PAGES[Rack::Request.new(env).path]
    return [404, { "Content-Type" => "text/plain" }, ["Not Found"]] unless body

    [200, { "Content-Type" => "text/html" }, [body]]
  end
end
