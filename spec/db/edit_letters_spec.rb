RSpec.describe "10 - Eigene Briefe bis zum Schließen bearbeiten", story: "CARD-10" do
  let(:room) { create_mailbox("SPEC-10") }
  let(:anna) { join(room, "Anna") }
  let(:ben)  { join(room, "Ben") }
  let(:cem)  { join(room, "Cem") }

  before do
    write_letter(room, from: anna, to: ben, text: "Erste Fassung")
    write_letter(room, from: ben, to: cem, text: "Von Ben")
  end

  let(:annas_letter) { my_letters(room, anna).first }

  context "solange der Einwurf offen ist" do
    it "sieht Anna ihre eigenen Briefe mit Empfänger und Text, und nur ihre" do
      letters = my_letters(room, anna)
      aggregate_failures do
        expect(letters.size).to eq(1)
        expect(letters.first).to include("to_name" => "Ben", "a1" => "Erste Fassung")
      end
    end

    it "sieht Ben nach dem Öffnen nur Annas geänderte Fassung" do
      change_letter(room, anna, annas_letter["letter_id"], text: "Zweite Fassung")
      close_and_open_letters(room)
      expect(letters_with_sender(room, ben)).to eq([["Zweite Fassung", "Anna"]])
    end

    it "bekommt Ben einen gelöschten Brief nicht" do
      delete_letter(room, anna, annas_letter["letter_id"])
      close_and_open_letters(room)
      aggregate_failures do
        expect(letters_with_sender(room, ben)).to eq([])
        expect(mailbox_state(room, ben)["inbox"]).to eq(0)
      end
    end

    it "kann niemand anderes Annas Brief ändern oder löschen" do
      aggregate_failures do
        expect { change_letter(room, ben, annas_letter["letter_id"], text: "Fake") }
          .to raise_error(PG::RaiseException, /nicht dein Brief/)
        expect { delete_letter(room, ben, annas_letter["letter_id"]) }
          .to raise_error(PG::RaiseException, /nicht dein Brief/)
      end
    end

    it "kann ohne Annas persönlichen Schlüssel niemand ihre Briefe sehen oder ändern" do
      aggregate_failures do
        expect { my_letters(room, anna, key: "falsch") }.to raise_error(PG::RaiseException, /nicht angemeldet/)
        expect { change_letter(room, anna, annas_letter["letter_id"], text: "Fake", key: "falsch") }
          .to raise_error(PG::RaiseException, /nicht angemeldet/)
      end
    end
  end

  context "wenn der Einwurf geschlossen ist" do
    it "kann Anna ihren Brief weder ändern noch löschen" do
      id = annas_letter["letter_id"]
      close_mailbox(room)
      aggregate_failures do
        expect { change_letter(room, anna, id, text: "Zu spät") }.to raise_error(PG::RaiseException, /geschlossen/)
        expect { delete_letter(room, anna, id) }.to raise_error(PG::RaiseException, /geschlossen/)
      end
    end
  end
end
