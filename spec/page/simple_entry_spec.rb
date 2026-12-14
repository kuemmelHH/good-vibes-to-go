# Karte 8: Was die Seite selbst mitbringen muss, damit der Einstieg ohne Erklärung
# und auch hinter Firmen-Firewalls klappt. Geprüft wird die ausgelieferte index.html.
RSpec.describe "8 - Einfacher Einstieg für Teilnehmende", story: "CARD-8" do
  root = File.expand_path("../..", __dir__)
  let(:html) { File.read(File.join(root, "index.html"), encoding: "UTF-8") }

  it "nennt den Button zum Beitreten „Mitmachen“" do
    join_form = html[%r{<form id="joinF".*?</form>}m]
    expect(join_form).to include(">Mitmachen</button>")
  end

  it "bestätigt nach dem Einwerfen sichtbar, an wen der Brief ging" do
    aggregate_failures do
      expect(html).to match(/id="sentMsg"[^>]*role="status"|role="status"[^>]*id="sentMsg"/)
      expect(html).to include("ist eingeworfen")
    end
  end

  it "zeigt oben eine Anleitung in drei Schritten" do
    steps = html[%r{<ol[^>]*id="steps".*?</ol>}m].to_s
    aggregate_failures do
      expect(steps.scan("<li").size).to eq(3)
      expect(steps).to include("Vornamen eingeben")
      expect(steps).to include("Umschlag")
      expect(steps).to include("gemeinsam")
    end
  end

  it "lädt Gestaltung und Schrift nur vom eigenen Server" do
    external = html.scan(%r{<link[^>]+href="(https?://[^"]+)"}).flatten
    local_css = html.scan(%r{<link[^>]+rel="stylesheet"[^>]+href="([^"h][^"]*)"}).flatten
    aggregate_failures do
      expect(external).to eq([])
      expect(html).not_to include("fonts.googleapis.com")
      expect(local_css).not_to be_empty
      local_css.each { |path| expect(File).to exist(File.join(root, path)) }
      html.scan(/url\(["']?([^"')]+\.woff2)/).flatten.each { |font| expect(File).to exist(File.join(root, font)) }
    end
  end
end
