RSpec.describe "11 - Absender beim Öffnen zeigen", story: "CARD-11" do
  let(:room) { create_mailbox("SPEC-11") }
  let(:anna) { join(room, "Anna") }
  let(:ben)  { join(room, "Ben") }
  let(:cem)  { join(room, "Cem") }

  before do
    write_letter(room, from: anna, to: ben, text: "Für Ben")
    write_letter(room, from: ben, to: cem, text: "Für Cem")
  end

  context "solange die Briefe versiegelt sind" do
    it "verrät der Briefkasten niemandem, wer wem geschrieben hat" do
      aggregate_failures do
        [anna, ben, cem].each do |person|
          state = mailbox_state(room, person)
          expect(state["people"].map(&:keys).uniq).to eq([%w[id name count]])
          expect(letters_with_sender(room, person)).to eq([])
        end
      end
    end
  end

  context "wenn die Moderation alle Briefe öffnet" do
    before { close_and_open_letters(room) }

    it "steht auf jedem Brief der Vorname der Schreiberin" do
      aggregate_failures do
        expect(letters_with_sender(room, ben)).to eq([["Für Ben", "Anna"]])
        expect(letters_with_sender(room, cem)).to eq([["Für Cem", "Ben"]])
      end
    end

    it "sieht jede Person weiterhin nur ihre eigenen Briefe" do
      expect(letters_with_sender(room, anna)).to eq([])
    end
  end

  context "wenn die Moderation eine Schreiberin aus dem Briefkasten entfernt" do
    it "bleiben ihre Briefe erhalten, nur ohne Namen" do
      remove_person(room, anna)
      close_and_open_letters(room)
      expect(letters_with_sender(room, ben)).to eq([["Für Ben", nil]])
    end
  end

  it "lässt sich das Setup-Skript erneut ausführen, ohne Briefkästen oder Briefe zu verlieren" do
    TestDatabase.connection.exec(File.read(TestDatabase::SETUP_SQL))
    close_and_open_letters(room)
    expect(letters_with_sender(room, ben)).to eq([["Für Ben", "Anna"]])
  end
end
