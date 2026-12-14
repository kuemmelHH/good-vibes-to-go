RSpec.describe "3 - Briefe privat bis zum Öffnen", story: "CARD-3" do
  let(:room) { create_mailbox("SPEC-1") }
  let(:anna) { join(room, "Anna") }
  let(:ben)  { join(room, "Ben") }
  let(:cem)  { join(room, "Cem") }

  context "wenn Anna Ben einen Brief schreibt und die Briefe noch versiegelt sind" do
    before { write_letter(room, from: anna, to: ben, text: "Du hörst richtig zu.") }

    it "sieht Ben die Anzahl seiner Briefe" do
      expect(mailbox_state(room, ben)["inbox"]).to eq(1)
    end

    it "bekommt Ben noch keinen Inhalt" do
      expect(letters_of(room, ben)).to eq([])
    end
  end

  context "wenn die Moderation alle Briefe öffnet" do
    before do
      write_letter(room, from: anna, to: ben, text: "Für Ben")
      write_letter(room, from: ben, to: cem, text: "Für Cem")
      close_and_open_letters(room)
    end

    it "sieht jede Person genau ihre eigenen Briefe" do
      aggregate_failures do
        expect(letters_of(room, ben)).to eq(["Für Ben"])
        expect(letters_of(room, cem)).to eq(["Für Cem"])
        expect(letters_of(room, anna)).to eq([])
      end
    end
  end

  context "ohne den persönlichen Schlüssel" do
    before { close_and_open_letters(room) }

    it "kann niemand im Namen einer Person schreiben" do
      expect { write_letter(room, from: anna, to: ben, text: "Fake", key: "falsch") }
        .to raise_error(PG::RaiseException, /nicht angemeldet/)
    end

    it "kann niemand die Briefe einer Person lesen" do
      expect { letters_of(room, ben, key: "falsch") }
        .to raise_error(PG::RaiseException, /nicht angemeldet/)
    end

    %w[rooms people posts].each do |table|
      it "kann der Browser die Tabelle #{table} nicht direkt lesen" do
        expect { as_browser("select * from #{table}") }
          .to raise_error(PG::InsufficientPrivilege)
      end
    end
  end

  context "beim Speichern eines Briefs" do
    # Geändert mit Karte 11: der Absender wird gespeichert, sichtbar erst beim Öffnen (spec/db/sender_spec.rb).
    it "steht keine Uhrzeit dabei" do
      write_letter(room, from: anna, to: ben, text: "Danke!")
      columns = TestDatabase.connection.exec(<<~SQL).map { |r| [r["column_name"], r["data_type"]] }.to_h
        select column_name, data_type from information_schema.columns where table_name = 'posts'
      SQL
      stored = TestDatabase.connection.exec("select * from posts").to_a

      aggregate_failures do
        expect(columns.keys).to match_array(%w[id room to_person from_person a1 a2 sticker k])
        expect(columns.values).not_to include(a_string_matching(/time|date/))
        expect(stored.size).to eq(1)
      end
    end
  end
end
