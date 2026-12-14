# Good Vibes to Go – The Appreciation Drop

Digitale Wertschätzungstüte für Remote-Workshops. Alle schreiben Fanpost an ihre Teammitglieder. Die Briefe bleiben versiegelt, bis die Moderation sie am Ende für alle gleichzeitig öffnet.

Läuft als statische Seite auf **GitHub Pages**, die Briefe liegen in **Supabase**. Teilnehmende brauchen keinen Account.

## Einrichtung (ca. 15 Minuten, einmalig)

### 1. Supabase-Projekt anlegen
1. Auf [supabase.com](https://supabase.com) kostenlos registrieren → **New project**.
2. Region: **Central EU (Frankfurt)**. Ein Datenbank-Passwort vergeben (wird für die App nicht gebraucht).
3. Links **SQL Editor** → neue Query → den kompletten Inhalt von `supabase-setup.sql` einfügen → **Run**. Es sollte „Success“ erscheinen.
4. **Project Settings → API Keys** (bzw. „API“): die **Project URL** und den **Publishable key** (oder den älteren `anon public` key) kopieren.

### 2. Zugangsdaten eintragen
In `config.js` die beiden Platzhalter ersetzen und committen. Der Key darf öffentlich sein, die Datenbank ist über die Funktionen im SQL-Skript abgesichert. Den **secret / service_role key** bitte nie eintragen.

### 3. GitHub Pages einschalten
Im Repo: **Settings → Pages → Source: Deploy from a branch → `main` / `/ (root)`** → Save. Nach 1–2 Minuten ist die Seite unter `https://<dein-name>.github.io/<repo>/` erreichbar.

### 4. Briefkasten anlegen
Seite öffnen → **Neuen Briefkasten anlegen** → Code ausdenken (z. B. `MELLI-1512`). Du bekommst zwei Links:
- **Link fürs Team** → ins Conceptboard legen
- **Moderations-Link** → nur für dich, gut aufheben

## Ablauf im Workshop

| Wann | Was |
|---|---|
| Block 5, 1 Min. | Link im Conceptboard zeigen, Vorname eingeben lassen |
| Block 5, 8 Min. | Schreiben. Ein Satz pro Frage reicht, die zweite Frage ist optional |
| Block 5, 1 Min. | Moderation: **Einwurf schließen** |
| Outro, 2 Min. | Moderation: **Alle Briefe öffnen** → alle lesen still |
| Outro, 3 Min. | Ein Wort pro Person aufs Board: „Was hat dich berührt?“ |

In der Moderationsansicht siehst du, wie viele Briefe jede Person bekommen hat, aber nicht, was drinsteht. Wer wenig Post hat, wird orange markiert. Die Umschläge dieser Personen stehen bei allen automatisch vorn.

**Teamgröße:** Bis ca. 6 Personen klappt „alle für alle“ in 8 Minuten. Bei größeren Teams: „Schreib für mindestens 4 Personen“ oder den Briefkasten schon in einer Pause öffnen.

**Probelauf:** Mit **Testlauf zurücksetzen** werden alle Personen und Briefe dieses Briefkastens gelöscht.

## Datenschutz
- Auf jedem Brief steht, von wem er ist. Sichtbar wird der Name erst beim gemeinsamen Öffnen und nur für die Empfängerin. Briefe haben keinen Zeitstempel.
- **Update einer bestehenden Datenbank:** `supabase-setup.sql` einfach erneut im SQL Editor ausführen. Briefkästen und Briefe bleiben erhalten.
- Der Browser kann die Tabellen nicht direkt lesen. Briefe gibt nur die Funktion `gv_inbox` heraus: nur an die Empfänger:in (mit ihrem persönlichen Schlüssel) und erst nach dem Öffnen.
- Wer das Supabase-Projekt besitzt, kann im Dashboard Inhalte und Absender sehen. Nach dem Workshop am besten den Briefkasten zurücksetzen oder das Projekt löschen.
- Wer seinen Browser wechselt, verliert seine Anmeldung und muss neu beitreten. Doppelte Einträge kannst du in der Moderation entfernen.

## Technik & Gestaltung
- Oberfläche mit **Bootstrap 5.3.3** (liegt in `assets/`, keine Installation nötig), Farben über CSS-Variablen auf EnBW-Tiefblau `#000099` und EnBW-Orange `#FD951F` angepasst – zu finden im ersten `<style>`-Block der `index.html`.
- Der Header (Umschlag mit Herz, Zeitungsschnipsel-Titel) ist eine eigene SVG-Grafik.

## Schrift
Barlow (Google Fonts) als frei verfügbare, DIN-nahe Annäherung an die EnBW-Hausschrift. Falls ihr eine Lizenz für EnBW DIN Pro als Webfont habt: Dateien ins Repo legen und per `@font-face` einbinden.

## Specs

Die Specs prüfen, dass Briefe privat bleiben, bis die Moderation sie öffnet (Karte 3). Sie laufen bei jedem Push auf `main` und jedem Pull Request automatisch (GitHub Actions, Workflow „Specs“).

Lokal mit Ruby 3.3 und einer Postgres-Datenbank:

```
bundle install
DATABASE_URL=postgres://user:pass@localhost:5432/postgres bundle exec rspec
```

## Dateien
- `index.html` – die App
- `config.js` – Supabase-URL und Key
- `supabase-setup.sql` – Tabellen und Funktionen
- `spec/` – Specs, `.github/workflows/specs.yml` – automatischer Lauf
- `assets/` – Bootstrap und Schrift (Barlow, SIL Open Font License) direkt mitgeliefert, damit Firmen-Firewalls nichts sperren
