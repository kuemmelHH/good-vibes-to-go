# Karte 12: Die geöffnete Fanpost lässt sich über den Druckdialog als PDF speichern.
RSpec.describe "12 - Meine Fanpost als PDF speichern", story: "CARD-12" do
  let(:html) { File.read(File.expand_path("../../index.html", __dir__), encoding: "UTF-8") }
  let(:print_css) { html.scan(/@media\s+print\s*\{(.*?)\}\s*\}/m).flatten.join }

  it "bietet nach dem Öffnen den Button „Als PDF speichern“, der den Druckdialog öffnet" do
    open_view = html[%r{<section id="vOpen".*?</section>}m].to_s
    aggregate_failures do
      expect(open_view).to include(">Als PDF speichern</button>")
      expect(html).to include("window.print()")
    end
  end

  it "druckt nur die Briefe mit Titel, ohne Kopfbereich, Leiste, Anleitung, Buttons und Moderation" do
    aggregate_failures do
      %w[.hero nav #steps #vFac #copyB #pdfB].each { |part| expect(print_css).to include(part) }
      expect(print_css).to include("display:none")
      expect(html).to match(/id="printTitle"/)
    end
  end
end
