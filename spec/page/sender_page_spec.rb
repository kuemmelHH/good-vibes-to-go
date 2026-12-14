# Karte 11 auf der Seite: niemand soll glauben, er schreibe anonym.
RSpec.describe "11 - Absender beim Öffnen zeigen, auf der Seite", story: "CARD-11" do
  let(:html) { File.read(File.expand_path("../../index.html", __dir__), encoding: "UTF-8") }

  it "spricht nirgends mehr von anonym" do
    expect(html).not_to match(/anonym/i)
  end

  it "sagt vor dem Schreiben, dass der Name draufsteht und erst beim Öffnen sichtbar wird" do
    expect(html).to include("Dein Name steht auf dem Brief")
  end

  it "zeigt auf den geöffneten Briefen, von wem sie sind" do
    expect(html).to include("from_name")
  end
end
