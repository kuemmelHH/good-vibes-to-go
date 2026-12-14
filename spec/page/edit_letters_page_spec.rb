# Karte 10 auf der Seite: eigene Briefe stehen zum Bearbeiten und Löschen bereit.
RSpec.describe "10 - Eigene Briefe bearbeiten, auf der Seite", story: "CARD-10" do
  let(:html) { File.read(File.expand_path("../../index.html", __dir__), encoding: "UTF-8") }

  it "bietet eigene Briefe zum Bearbeiten und Löschen an und sagt, dass das nur in diesem Browser geht" do
    aggregate_failures do
      %w[gv_my_letters gv_letter_update gv_letter_delete].each { |fn| expect(html).to include(fn) }
      expect(html).to include(">Bearbeiten<")
      expect(html).to include(">Löschen<")
      expect(html).to include("nur in diesem Browser")
    end
  end
end
