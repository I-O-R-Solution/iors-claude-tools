# Gold-Standard-Durchlauf — Spark Beispiel

Kalibrier-Referenz fuer Ton und Tiefe. NICHT kopieren — das fiktive Projekt
"stimmgabel" zeigt, wie gefuellte Outputs aussehen. Wird von SKILL.md
Phase 3.1 bei Unsicherheit referenziert.

---

## Eingabe (reichhaltig, kein Frage-Block noetig)

> /spark Ich baue stimmgabel — ein Python-CLI-Tool fuer Podcast-Produzenten,
> das Interview-Audios per Whisper transkribiert und daraus zitierfaehige
> Passagen extrahiert. Drei Bereiche: Transkription (Whisper-Anbindung,
> Formate), Zitat-Extraktion (Scoring, Auswahl-Regeln), Export (Markdown,
> Notion). Regelmaessig: Audios verarbeiten, Zitate reviewen, Exports pruefen.

## Excellence-Anchor-Antworten (Beispiel-Qualitaet)

1. **Output-Vision:** "Produzent zieht eine 90-Minuten-Folge rein, trinkt
   einen Kaffee, kommt zurueck und sieht 12 Zitate, von denen er 10 sofort
   posten wuerde."
2. **Mess-Anker:** Descript-Praezision bei Timestamps, Readwise-Sorgfalt
   bei Zitat-Auswahl, ripgrep-Geschwindigkeitsgefuehl im CLI.
3. **Detail-Beweis:** Jedes exportierte Zitat hat einen klickbaren
   Timestamp, der auf die Sekunde genau sitzt.

## Tiefen-Pruefung (wie sie im Chat aussieht)

```
TIEFEN-PRUEFUNG
- Top-Level-Bereiche: transkription, zitat-extraktion, export
- Pro Bereich Unterthemen: transkription: whisper/formate · zitat-extraktion: scoring/auswahl-regeln · export: markdown/notion
- Tiefen-Entscheidung: alle drei: bereichs-claude (je 2 Unterthemen, je 1 Konzept)
- Bereichs-Art: alle drei: regal (Konzept-Dokumente, die bleiben)
- Pruefpunkte: Zitate reviewen (Produzent) · Exports pruefen (Produzent)
- Code-Profil: python
```

Die Pruefpunkte stehen woertlich in der Eingabe ("Zitate reviewen, Exports
pruefen") — nichts davon ist erfunden. Weil alle drei Bereiche Regale sind,
landen sie im Wegweiser der AGENTS.md, nicht in einer Werkbank.

## Baum (Ergebnis)

```
stimmgabel/
  AGENTS.md
  CLAUDE.md          (Pointer: @AGENTS.md)
  CONTEXT.md
  REFERENCES.md
  README.md
  .gitignore
  .python-version
  pyproject.toml
  decisions/
    TEMPLATE.md
    000-craft-principles.md
  src/stimmgabel/__init__.py
  tests/conftest.py
  transkription/CLAUDE.md
  zitat-extraktion/CLAUDE.md
  export/CLAUDE.md
```

## AGENTS.md (gekuerzt — so klingt gefuellt)

Daneben liegt `CLAUDE.md` mit exakt einer Zeile: `@AGENTS.md`.

```markdown
# stimmgabel — Zitierfaehige Passagen aus Podcast-Interviews

@CONTEXT.md
@REFERENCES.md

Die `@`-Zeilen sind zugleich Claude-Code-Imports; andere Tools folgen
der Klartext-Anweisung: CONTEXT.md und REFERENCES.md mitlesen.

CLI-Tool fuer Podcast-Produzenten: Whisper-Transkription rein,
posting-fertige Zitate mit exakten Timestamps raus.

## Project Understanding
- Whisper laeuft lokal, kein Cloud-Upload von Audios (Entscheidung, fix)
- Zielgruppe: Solo-Produzenten ohne Schnitt-Team

## Working Preferences
- CONTEXT.md ist Living-Doc — wenn `last_updated` >30 Tage: "Aktueller Stand" review. <!-- spark:living-doc -->

## Wegweiser
- Wenn ein Audio verarbeitet wird: lies `transkription/CLAUDE.md` → halte an
  bei: Transkript liegt vor, Timestamps unveraendert
- Wenn Zitate reviewt werden: lies `zitat-extraktion/CLAUDE.md` → halte an
  bei: Produzent markiert, welche er posten wuerde
- Wenn ein Export geprueft wird: lies `export/CLAUDE.md` → halte an bei:
  jeder Timestamp im Export ist klickbar
- Wenn nach dem Stand gefragt: CONTEXT.md „Aktueller Stand“ plus das, was
  auf der Platte liegt
- `decisions/` — Entscheidungen

Craft-Principles: siehe `decisions/000-craft-principles.md` — bei
Konflikt mit einer Saeule: Entscheidung anpassen, nicht Saeulen. <!-- spark:craft -->

## IMPORTANT — Critical Rules
- DO NOT commit Geheimnisse — alles in `.env`, `.env` ist in `.gitignore`.
- Timestamps sind heilig: jede Pipeline-Stufe reicht sie unveraendert durch.
```

Beachte: keine Fuellsaetze, jede Zeile verhindert einen konkreten Fehler.
Die Timestamp-Regel kommt direkt aus dem Detail-Beweis — so wandert der
Anchor in die Regeln. Kein Stand in AGENTS.md: der erste Fokus ("erstes
Transkript aus echter Folge") steht in CONTEXT.md unter "Aktueller Stand".

## Bereichs-CLAUDE.md — Form Regal (zitat-extraktion/CLAUDE.md)

```markdown
# zitat-extraktion — wie aus einem Transkript posting-fertige Zitate werden

## Form jeder Datei
Kern, Regeln, Beispiele aus echten Folgen, Offene Fragen.

## Sub-Themen
- `scoring.md` — woran ein Zitat gemessen wird
- `auswahl-regeln.md` — welche zwoelf bleiben

## Wer aendert
Der Produzent entscheidet die Regeln; Claude schlaegt vor.
```

## Bereichs-CLAUDE.md — Form Werkbank (anderes Projekt, zur Kalibrierung)

stimmgabel hat keine Werkbank. So sieht eine aus — ein Coaching-Projekt,
Bereich `erfahrungen/`, in dem nach jeder Sitzung ein Eintrag entsteht:

```markdown
# erfahrungen — aus jeder Sitzung einen Lern-Eintrag machen

## Liest
- Jedes Mal: `erfahrungen/VORLAGE.md`, `erfahrungen/LERNEN.md`
- Dieser Durchlauf: das Gespraech der eben beendeten Sitzung

Nicht laden: fruehere Eintraege, das persoenliche Profil.

## Ablauf
1. Eintrag nach der Vorlage schreiben, ohne Namen.
2. `coaching/gelerntes.md` im selben Zug aktualisieren.

## Schreibt
- `erfahrungen/JJJJ-MM-TT-<stichwort>.md` — ein Eintrag pro Sitzung

## Pruefung
Der Coach liest den Eintrag am naechsten Tag und bestaetigt: Steht
ehrlich drin, was nicht gewirkt hat?
```

Die Pruefung ist eine Handlung mit Person und Frage — nicht "Review".

## 000-craft-principles.md (gekuerzt)

```markdown
# Craft-Principles — stimmgabel
Status: Active
Datum: 2026-07-05

## Saeulen
1. Timestamps auf die Sekunde — oder das Zitat fliegt raus.
2. Lieber 10 posting-fertige Zitate als 40 Kandidaten.
3. Audio bleibt lokal — keine Cloud, kein Upload, keine Ausnahme.

## Wir wuerden lieber X als Y
- Lieber ein Zitat verwerfen als einen wackligen Timestamp shippen.
- Lieber laengere Laufzeit als Audio in fremde Haende.

## Anti-Beispiele — was passt NICHT zu uns
- "Top 50 Highlights" als Zitat-Flut — Kuratierung ist das Produkt.
- Cloud-Transkription als Speed-Option anbieten.
```

## Woran man den Gold-Standard erkennt

- Saeulen sind Ein-Zeilen-Entscheidungen, keine Werte-Prosa
- Anchor-Antworten tauchen wortnah in Regeln und Saeulen wieder auf
- Bereichs-Struktur spiegelt exakt die genannten Unterthemen — nicht mehr
- Der Wegweiser fuehrt nach Anlass und nennt, wo man anhaelt
- Der Stand steht an genau einer Stelle (CONTEXT.md)
- Jede Pruefung stammt aus der Eingabe des Users
- Kein einziger `<...>`-Platzhalter im Ergebnis
