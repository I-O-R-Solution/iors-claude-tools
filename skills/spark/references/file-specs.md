# Pflicht-Files Spezifikation — Spark

Wird von `SKILL.md` Phase 3.1 geladen. Konkrete Aufbau-Specs pro Pflicht-File.
Workflow-Regeln (Goldene Regel, Idempotenz, Konflikt-Verhalten) bleiben in
SKILL.md.

---

## 1. AGENTS.md (Substanz) + CLAUDE.md (Pointer, 1 Zeile)

Zeilen-Caps prueft verify.sh (Gate 2, zweistufig: Richtwert = WARN, hartes
Cap = FAIL; die Zahlen stehen nur dort, Begruendung in `rationale.md`).
Eine WARN ist die richtige Antwort auf echte Substanz — nicht das Streichen
von Wahrem. Was auslagerbar ist, gehoert nach `CONTEXT.md`, `REFERENCES.md`
oder in eine Bereichs-`CLAUDE.md`.

Die Substanz liegt in `AGENTS.md` — dem Standard, den Codex direkt liest.
`CLAUDE.md` ist NUR ein Pointer, exakt eine Zeile, kein Frontmatter,
kein weiterer Text:

```
@AGENTS.md
```

Claude Code expandiert den Import beim Start und liest damit dieselbe
Substanz. Bereichs-Dateien in Unterordnern bleiben normale `CLAUDE.md`
(Codex-Verhalten bei verschachtelten AGENTS.md ungeprueft — nicht umstellen).

Aufbau AGENTS.md in dieser Reihenfolge:

- H1: Projektname + Halbsatz worum es geht
- Direkt darunter zwei Imports plus eine Klartext-Zeile:
  ```
  @CONTEXT.md
  @REFERENCES.md

  Die `@`-Zeilen sind zugleich Claude-Code-Imports; andere Tools folgen
  der Klartext-Anweisung: CONTEXT.md und REFERENCES.md mitlesen.
  ```
  (Ohne die Imports waeren beide Files unsichtbar fuer Claude.)
- 2-3 Saetze: was genau, fuer wen
- Sektionen die diese drei Informations-Typen abdecken (Sektions-Namen frei):
  - **Project Understanding** — Ziele, getroffene Entscheidungen, harte
    Rahmenbedingungen
  - **People Context** — wer arbeitet mit, fuer wen wird gebaut. Solo:
    "ich + Claude als Sparringspartner"
  - **Working Preferences** — Sprache, Workflow-Regeln, Bestaetigungs-Punkte.
    **Pflicht-Zeile fuer Living-Doc-Vertrag** — Satz frei formulierbar,
    der Anker-Kommentar am Zeilenende ist Pflicht (verify.sh greppt ihn):
    > CONTEXT.md ist Living-Doc — wenn `last_updated` >30 Tage: "Aktueller Stand" review. <!-- spark:living-doc -->
- **Wegweiser** (immer; ersetzt den frueheren Dokument-Index und den
  frueheren "Aktuellen Fokus") — nach **Anlass**, nicht nach Ordner. Je Zeile:
  *Wenn `<Anlass>`: lies `<Pfad>` → halte an bei `<Pruefung oder Ergebnis>`.*
  - eine Zeile pro Taetigkeit, die der User genannt hat
  - hat der Anlass einen eigenen Befehl (Slash-Command oder Skript), nennt die
    Zeile ihn zusaetzlich zum Pfad der Befehls-Datei, sinngemaess:
    > Wenn jemand ein Thema bringt: Start mit `/sitzung` (`.claude/commands/sitzung.md`).
  - Pflicht-Zeile fuer den Stand, sinngemaess:
    > Wenn nach dem Stand gefragt: CONTEXT.md „Aktueller Stand“ plus das, was auf der Platte liegt.
  - Ordner ohne eigenen Anlass: eine kurze Ortszeile darunter
    (`decisions/` — Entscheidungen)

  **Kein Stand in AGENTS.md.** Fokus, offene Punkte und Zaehlungen stehen
  nur in CONTEXT.md (Sektion 2). CONTEXT.md ist per Import ohnehin geladen —
  eine zweite Stand-Angabe hier veraltet getrennt von der ersten.
- **Eine Zeile zu Craft-Principles (Pflicht, Anker am Zeilenende):**
  > Craft-Principles: siehe `decisions/000-craft-principles.md` — bei
  > Konflikt mit einer Saeule: Entscheidung anpassen, nicht Saeulen. <!-- spark:craft -->
- **GANZ ZUM SCHLUSS**: `## IMPORTANT — Critical Rules` mit max 3
  Always-On-Regeln (mehr Marker = Inflation). Pflicht-Eintrag wortwoertlich
  — aber NUR bei Code-Profil ≠ none oder wenn Secrets/APIs vorkommen (bei
  reinen Doku-/Wissensprojekten entfaellt die Zeile):
  > DO NOT commit Geheimnisse — alles in `.env`, `.env` ist in `.gitignore`.

**Goldene Regel** (Boris Cherny): Frag bei jeder Zeile "wuerde Claude ohne
diese Zeile einen Fehler machen?". Wenn nein — weglassen.

**Regel ja, Nutzlast nein.** In AGENTS.md steht, was immer gilt, und wohin
man geht. Herkunft, Begruendung, Zitat-Beleg und die Geschichte einer
Entscheidung sind Nutzlast: sie wandern an ihren Ort (Bereichs-`CLAUDE.md`,
`decisions/NNN-<thema>.md`, CONTEXT.md), in AGENTS.md bleibt die Regel plus
Pfad. Probe pro Absatz: Laesst er sich streichen, ohne dass sich eine
Handlung aendert? Dann ist er Nutzlast.

**Regeln pro Instruktionsdatei (AGENTS.md UND Bereichs-CLAUDE.md):**
- Jede Regel ueberpruefbar ("Funktionen max 40 Zeilen" statt "sauber coden")
- Trigger-Action-Format wo moeglich ("Wenn X, tu Y")
- Format-Regeln gehoeren in Linter, nicht hier
- Nur projektspezifische Abweichungen vom Default — den Default kennt Claude

Beispiele fuer echte Abweichungen die rein duerfen:
- "TypeScript: kein `any`, auch nicht `as any`" (geht ueber strict-mode hinaus)
- "Python: Type-Hints auf alle Funktions-Signaturen pflicht, auch Tests"
- "Tests laufen gegen echte Postgres, nicht gegen Mocks"

Reine Defaults wie "verwende async/await" oder "pytest fuer Tests" gehoeren
NICHT in AGENTS.md.

---

## 2. CONTEXT.md (~40 Zeilen)

Hintergrund und Why. **Pflicht-Frontmatter am Datei-Anfang:**
```yaml
---
last_updated: <heute>
review_after_days: 30
---
```

Sektionen in dieser Reihenfolge:

- **Worum geht es** — 2-4 Saetze, was und fuer wen
- **Excellence-Anchor** (aus Phase 1.6 — drei Sub-Sektionen):
  - Output-Vision: <Antwort 1>
  - Mess-Anker: <Antwort 2>
  - Detail-Beweis: <Antwort 3>
- **Stakeholder/Mitwirkende**
- **Erfolgskriterien** (aus Detail-Beweis ableiten falls leer)
- **Aktueller Stand** (initial: "Tag 1 — Geruest steht.") — das **einzige
  Zuhause** fuer Stand und Fokus im ganzen Projekt: Datum, was steht, max 3
  Punkte was JETZT dran ist. Nichts abschreiben, was die Platte beantwortet
  ("17 Entwuerfe", "noch keine Sitzung") — solche Saetze sind beim naechsten
  Speichern unwahr. Stattdessen den Ort nennen, an dem man es abliest.

Mit Inhalt aus Beschreibung gefuellt — leer wo User nichts gesagt hat.

---

## 3. REFERENCES.md

Externe Quellen: API-Doku, Tools, Doku-Links, Repos. **Keine API-Keys**
(gehoeren in `.env`).

Sektionen:
- **Externe Systeme** (APIs/DBs/Services aus Beschreibung)
- **Inspirations-Quellen** — die Mess-Anker aus Excellence-Anchor:
  Werke/Produkte/Personen an denen wir uns messen, mit Link wenn vorhanden
  und einer Zeile warum

---

## 4. README.md

Fuer Menschen, GitHub-sichtbar:
```
# <Projektname>
<Ein Absatz Erklaerung>
## Setup
<konkrete Befehle wenn Code-Profil aktiv, sonst weglassen>
```

---

## 5. .gitignore

Anzahl-Regel (genau eines im Root, auch bei hybrid): SSoT ist die
Anti-Pattern-Liste in SKILL.md. Standard-Ignores fuer Secrets/OS. Bei
Code-Profil sprach-spezifisch erweitern (siehe `references/code-profiles.md`).

---

## 6. decisions/TEMPLATE.md

ADR-Stil mit Pflicht-Feldern: Title, Status, Context, Decision,
Consequences. Platzhalter in spitzen Klammern.

---

## 7. decisions/000-craft-principles.md (Pflicht)

```
# Craft-Principles — <Projektname>
Status: Active
Datum: <heute>

Die unverhandelbaren handwerklichen Saeulen dieses Projekts. Wenn eine
Entscheidung diese verletzt — Entscheidung anpassen, nicht Saeulen.

## Saeulen

1. <Saeule 1 — eine Zeile, kraftvoll>
2. <Saeule 2>
3. <Saeule 3>
(4-5 wenn extrahiert)

## Wir wuerden lieber X als Y

(Konkrete Tradeoff-Beispiele wie das Projekt sich entscheiden wuerde.
Pro Saeule mindestens ein Beispiel — kein "Was wenn", sondern "Wir wuerden
lieber X als Y".)

## Anti-Beispiele — was passt NICHT zu uns

(Was wuerden wir nicht tun, auch wenn andere Projekte das machen. Pro
Saeule mindestens eines.)
```

Saeulen, Tradeoffs und Anti-Beispiele aus Beschreibung + Excellence-Anchor
extrahieren. Bei zu wenig Material: Kandidaten zeigen + User fragen.

## 8. .spark-frische (Frische-Tabelle, optional — KEIN Pflicht-File)

Opt-in: spark legt diese Datei nicht automatisch an. Ohne sie prueft der
Verifier `CONTEXT.md` gegen alle `.md` bis Tiefe 3 — das deckt das
Haupt-Living-Doc ab. Die Tabelle lohnt sich erst, wenn mehrere Living-Docs
verschiedene Gegenstaende haben. Dann sagt sie dem Verifier, welches Doc
welchen Gegenstand beschreibt.

Format: je Zeile `doc|glob glob …`. Leerzeilen und `#`-Zeilen werden ignoriert.
Die Globs stehen relativ zum Projekt-Root.

```
# Living-Doc | woran es gemessen wird
CONTEXT.md|<inhaltsordner>/*.md <inhaltsordner>/*/*.md decisions/*.md
REFERENCES.md|<quellordner>/*/*.md
```

Konkret befuellen aus den Bereichen, die in Phase 1 genannt wurden — je Bereich
ein Glob. Spekulative Ordner **nicht** eintragen (Tiefen-Prinzip): eine Zeile, die
auf nichts zeigt, prueft nichts und taeuscht Deckung vor.

**Warum es diese Datei gibt.** Der Living-Doc-Vertrag in `AGENTS.md` ist ein Satz.
Gate 5 prueft, dass der Satz dasteht — nicht, dass er eingehalten wird. Im Projekt,
aus dem dieser Befund stammt, sind an EINEM Tag vier Dokumente unwahr geworden,
waehrend der Vertrag korrekt dastand. Diese Tabelle macht ihn messbar.
<!-- Herkunft: ADR 0006 A/B, Projekt "Claude Code richtig nutzen", 13.08.2026. -->

**Was sie nicht kann:** Sie vergleicht Zeitstempel, nicht Wahrheit. Wer ein
Living-Doc anfasst, ohne es zu lesen, kommt durch. Die Zusage lautet "du hast
hingesehen", nicht "es stimmt".

---

## 9. Bereichs-CLAUDE.md — ein Vertrag, zwei Formen

Wird von `SKILL.md` Phase 3.2 geladen. Der Dateiname bleibt `CLAUDE.md`
(Claude Code laedt sie von selbst, sobald im Ordner gelesen wird). Die
Bereichs-Art aus der Tiefen-Pruefung waehlt die Form. Zeilen-Cap: verify.sh
Gate 2.

Fuer beide Formen gilt:

- Pfade in Backticks, ab Projekt-Root oder relativ zur Datei, und sie
  muessen aufloesen (verify.sh Gate 8 prueft das).
- Kein Stand, keine "Naechsten Schritte", keine Zaehlungen (Sektion 2).
- Optional am Ende: `## Rules fuer dieses Modul`, wenn der Bereich eigene
  Regeln hat.

### Form Regal — gleichfoermige Dateien, die bleiben

```
# <bereich> — <was hier liegt, ein Halbsatz>

## Form jeder Datei
<Pflicht-Abschnitte in Reihenfolge. Falls es einen Status gibt: die eine
Status-Zeile und ihre erlaubten Werte.>

## Sub-Themen
- `<datei-oder-ordner>` — <ein Stichwort in den Worten des Users>

## Wer aendert
<Wer schreiben darf und wer bestaetigt.>
```

Unter "Sub-Themen" steht jede `.md`-Datei des Ordners genau einmal (Gate 8
warnt bei Luecken). Ausnahme: Ein Ordner, der eine Serie haelt, nennt
stattdessen ihr Muster (`*.md` oder `JJJJ-MM-TT-<stichwort>.md`).
Am Tag 1 gibt es die Dateien noch nicht: dann je genanntem Unterthema eine
Zeile mit dem geplanten Dateinamen.

### Form Werkbank — hier entsteht jedes Mal etwas Neues

```
# <bereich> — <die eine Aufgabe, ein Halbsatz>

## Liest
- Jedes Mal: `<pfad>` (Regelwerk, Vorlage)
- Dieser Durchlauf: `<pfad oder muster>`

Nicht laden: <was ein eifriger Agent faelschlich mitlaedt>

## Ablauf
1. <kurz, nummeriert; ein Schritt, der ein Befehl ist, nennt den Befehl>

## Schreibt
- `<muster>` — <wohin und in welcher Form>

## Pruefung
<Genau eine, als Handlung: wer oder was prueft was.>
```

Regeln fuer die Werkbank:

- **"Liest" trennt** Bleibendes (jedes Mal) von dem, was dieser Durchlauf
  mitbringt. Die Zeile "Nicht laden" nur, wenn es etwas gibt, das ein Agent
  sonst faelschlich mitnimmt.
- **"Ablauf" haelt keine Regeln.** Regeln stehen im Regal, auf das "Liest"
  zeigt; hier steht nur die Reihenfolge.
- **"Pruefung" ist genau eine konkrete Handlung** einer Person, eines
  Skripts oder eines Modells: "Der Produzent liest die zwoelf Zitate und
  markiert, welche er posten wuerde", "`pytest tests/export` ist gruen". Nie
  "Review", nie "Qualitaet pruefen". Sie kommt aus den Pausen, die der User
  im Durchlauf genannt hat — der Detail-Beweis im Kleinen, pro Schritt. Nie
  erfinden: eine Pruefung, die der User nicht genannt hat, ist eine
  erfundene Tatsache. Hat er keine genannt:
  `<!-- TODO: Pruefung — nachtragen, wenn der erste Durchlauf gelaufen ist -->`

### Welche Art? Und wohin mit einer Regel?

Im Zweifel Regal. Eine Werkbank ist ein Bereich nur, wenn dort bei jedem
Durchlauf etwas Neues entsteht (Eintraege, Entwuerfe, Exporte).

**Zwei Lade-Mechanismen — den richtigen waehlen (nicht beide fuer dasselbe):**

| Regel haengt an … | Ablage | Laedt |
|---|---|---|
| einem **Ordner** ("wenn hier gearbeitet wird") | `<bereich>/CLAUDE.md` | sobald Claude eine Datei in diesem Ordner liest |
| einem **Dateityp oder Glob** ("alle `*.test.ts`", "alles unter `src/api/`") | `.claude/rules/<thema>.md` mit `paths:`-Frontmatter | sobald Claude eine matchende Datei liest — ordnerunabhaengig |

Beides laedt on-demand und belastet das Always-On-Budget nicht. `.claude/rules/`
nur anlegen, wenn der User Regeln nennt, die an Dateitypen statt an Ordnern
haengen — kein leeres `rules/`-Verzeichnis auf Vorrat (Spekulatives weglassen).
Frontmatter-Form:

```
---
paths:
  - "src/api/**/*.ts"
---
```

Rules OHNE `paths:` laden unconditional beim Launch und zaehlen voll zum
Budget — in `spark`-Projekten deshalb nie ohne `paths:` anlegen; unbedingte
Regeln gehoeren in AGENTS.md. <!-- Belege: rationale.md -->

**Warnung fuer den Bereichs-CLAUDE.md-Pfad:** Nach `/compact` wird nur die
Root-CLAUDE.md neu von Platte eingespielt. Bereichs-Files und `paths:`-Rules
kommen erst zurueck, wenn dort wieder gelesen wird. Was ausnahmslos gelten
muss, gehoert deshalb nach AGENTS.md (Root) oder in einen Hook — nicht in eine
Bereichs-CLAUDE.md.

---

## 10. Kaltstart-Probe — Auftrag an den frischen Subagent

Wird von `SKILL.md` Phase 4.3 geladen. Der Subagent bekommt nur den
Projektpfad — keine Beschreibung, kein Gespraechsverlauf. Er liest wie ein
Agent ohne Gedaechtnis und meldet je Punkt JA/NEIN mit Beleg-Pfad,
**Ausgabe hart begrenzt auf 15 Zeilen**:

1. **Einstieg.** Aus `AGENTS.md` plus hoechstens zwei weiteren Lesevorgaengen:
   Was ist das hier, und wohin gehe ich fuer `<eine vom User genannte
   Taetigkeit>`?
2. **Vertrag.** Eine Werkbank waehlen: Nennt ihre `CLAUDE.md`, was gelesen
   wird, die Aufgabe, was geschrieben wird und die eine Pruefung? (Kein
   Werkbank-Bereich vorhanden: Punkt entfaellt.)
3. **Stand.** Laesst sich der Stand allein von der Platte ablesen — CONTEXT.md
   "Aktueller Stand" plus das, was existiert?
4. **Doppelt.** Steht ein Fakt an zwei Stellen (Stand, Zaehlung, Regel)?
5. **Nutzlast.** Traegt `AGENTS.md` Herkunft, Begruendung oder Belege statt
   Regel plus Verweis?

**Bei einem Befund: Struktur reparieren** — Datei verschieben, teilen oder
Verweis setzen. Nicht mehr erklaeren. Danach die Probe einmal wiederholen;
bleibt ein Befund, dem User zeigen statt weiter nachbessern. Im
Migrations-Modus gilt SKILL.md Phase 3.0: Befunde in bestehenden Dateien nur
zeigen, nie ungefragt umbauen.

**Was der Subagent meldet, ist ein Hinweis, kein Messwert.** Bevor ein Befund
repariert oder dem User genannt wird: die genannte Stelle selbst nachlesen.

**Subagent nicht verfuegbar:** fail-loud melden, die fuenf Punkte selbst
durchgehen und im Abschluss kennzeichnen: "selbst geprueft, kein frischer
Blick". (Warum diese Probe: `rationale.md`)
