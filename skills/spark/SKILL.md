---
name: spark
description: Legt ein neues Projekt mit intelligenter Tiefen-Ableitung an — Excellence-Anchor (3 Schleifstein-Fragen), Craft-Principles als 0er-ADR, AGENTS.md-Substanz mit CLAUDE.md-Pointer, Migrations-Modus fuer bestehende Ordner. Triggert bei "neues Projekt", "Projekt anlegen", "Projekt starten", "scaffold", "bootstrap", "spark", "Projekt-Start", "Grundgeruest", "kick off", "neues Repo".
---

# Spark — Projekt-Start mit Tiefe (Schleifstein-Edition)

**Spark ist Quality-First Bootstrap** — Schleifstein am Tag 1, nicht Speed-MVP.

Aus einer Beschreibung (oder einem Frage-Block mit bis zu sechs Fragen) entsteht eine intelligent abgeleitete
Struktur: Pflicht-Files (Phase 3.1), Excellence-Anchor, Craft-Principles als
0er-ADR, optional Code-Skelett — idempotent, mit Auto-Review der AGENTS.md.

**Zweck:** Maximaler Qualitaets-Schliff am Tag 1 — die Axt scharf machen,
bevor gehackt wird.

## TIEFEN-PRINZIP (Kern-Regel)

Unterthemen die der User nennt — in jeder Form (Bullets, Kommas, Prosa) und
Anzahl (eines, zwei, zehn) — sind **Spezifikation**, nicht Stichworte. Sie
muessen in der Struktur sichtbar werden:

- **0 Unterthemen, Bereich nur abstrakt erschlossen** → weglassen
- **0 Unterthemen, Bereich explizit genannt** → leerer Ordner
- **1+ Unterthemen, je ein Konzept-Dokument** → Bereichs-`CLAUDE.md`
- **1+ Unterthemen, je mehrere Artefakte** (Templates/Varianten/Beispiele in
  Mehrzahl) → Bereichs-`CLAUDE.md` plus Sub-Ordner pro Thema

"Im Zweifel weglassen" gilt nur fuer **Spekulatives**. Genanntes wird immer
abgebildet, auch bei nur einem Unterthema.

## Phase 0 — Modus erkennen

### 0.1 Eingangs-Erkennung (kein Frage-Reflex)

Pruefe die User-Eingabe nach `/spark` oder dem Trigger-Satz:

- **Reichhaltig** (≥200 Zeichen UND ≥1 Tool/Service/Audience genannt UND ≥1
  Verb-Aktivitaet) → direkt zu Phase 1, **keine Basis-Fragen** (die
  Schleifstein-Fragen aus Phase 1.6 laufen trotzdem)
- **Knapp** (<200 Zeichen oder fehlt Audience/Aktivitaet) → kombinierter
  Frage-Block (0.2)
- **Migrations-Hinweis** im Eingang ("bestehend", "existing", "migration",
  "vorhandenes") → Migrations-Modus aktivieren

### 0.2 Kombinierter Frage-Block (nur bei knapper Eingabe)

ALLE Fragen in EINEM nummerierten Block stellen — die 3 Basis-Fragen UND die
3 Schleifstein-Fragen aus Phase 1.6. Kein zweiter Frage-Durchgang spaeter:
bei knapper Eingabe ist DIES der einzige Ping-Pong.

> 1. Was baust du genau und fuer wen? (2-4 Saetze, Problem + Zielgruppe)
> 2. Welche Tools/Plattformen/Services spielen rein? (Liste oder "keine")
> 3. Geh einen typischen Durchlauf von Anfang bis Ende durch: Was passiert
>    der Reihe nach, und wo haeltst du an und schaust drauf, bevor es
>    weitergeht?
> 4.-6. Die drei Schleifstein-Fragen — Output-Vision, Mess-Anker,
>    Detail-Beweis (Wortlaut aus Phase 1.6 uebernehmen)

Bei Migrations-Modus zusaetzlich: "Pfad des bestehenden Ordners?"
Bei `--skip-anchor`: nur Fragen 1-3.

### 0.3 Modus festlegen

- **Neu**: Zielordner wird angelegt, Trio + README + .gitignore + decisions
- **Migration**: Code/Dateien unangetastet, nur Pflicht-Files + ggf. Sub-
  Ordner-Skelett werden hinzugefuegt (siehe Phase 3.0 Konflikt-Verhalten)

### 0.4 Evidenz-Scan (nur Migrations-Modus, read-only)

Vor der Tiefen-Pruefung den bestehenden Ordner scannen — nichts schreiben:

- Config-Files suchen (`pyproject.toml`, `package.json` + `tsconfig.json`,
  `Cargo.toml`, `go.mod`) → Code-Profil aus Evidenz ableiten. **Bei Konflikt
  mit der Beschreibung gilt die Evidenz** — was auf der Platte liegt, stimmt.
- Vorhandene README/Docs lesen → Kandidaten fuer CONTEXT.md "Worum geht es"
- Top-Level-Ordner erfassen → als bestehende Bereiche in die Tiefen-Pruefung
  uebernehmen (werden NICHT neu angelegt, nur gemappt)

Ergebnis sichtbar zeigen, max 4 Zeilen: Titel `EVIDENZ-SCAN`, je eine Zeile
Code-Profil / Doku-Funde / bestehende Bereiche.

## Phase 1 — Tiefen-Pruefung (sichtbar, max 8 Zeilen)

Vor dem Bauen im Output zeigen:

```
TIEFEN-PRUEFUNG
- Top-Level-Bereiche: <name1, name2, ...>
- Pro Bereich Unterthemen: <bereich1: a/b>, <bereich2: ...>
- Tiefen-Entscheidung: <bereich1: flach | bereichs-claude | claude+sub>
- Bereichs-Art: <bereich1: regal | werkbank>
- Pruefpunkte: <werkbank1: wer oder was prueft was | TODO>
- Code-Profil: <python | node-ts | node | rust | go | hybrid | none>
- Annahmen: <max 2 Zeilen, nur falls echt riskant>
```

**Bereichs-Art:** Regal (gleichfoermige Dateien, die bleiben) oder Werkbank
(jeder Durchlauf erzeugt Neues). **Pruefpunkte** sind die Pausen, die der
User im Durchlauf nennt; nennt er keine, steht `TODO`. Formen und Regeln:
`references/file-specs.md` Sektion 9.

**Wenn die Eingabe nicht ausreicht:** STOPP, nichts anlegen — Kriterien und
Verhalten stehen in den ABBRUCH-Kriterien (unten, einzige Quelle).

## Phase 1.5 — Code-Profil erkennen (conditional)

Aus Beschreibung Sprache/Framework parsen:

- **Python-Signal**: "Python", "FastAPI", "Django", "Flask", "uv", "pytest",
  "Poetry" → Profil `python`
- **Node-Signal**: "Node", "Express", "Next.js", "React", "Vue", "Svelte",
  "Bun", "Deno", "Astro" → Profil `node` (oder `node-ts` wenn TypeScript
  genannt)
- **Rust-Signal**: "Rust", "Cargo", "Axum", "Tokio", "Actix" → `rust`
- **Go-Signal**: "Go", "Golang", "Gin", "Echo", "Fiber" → `go`
- **Mehrsprachig**: mehrere Signale → Profil `hybrid`, pro Sprache eigener
  Top-Level-Ordner (z.B. `backend/` Python, `frontend/` Next.js), Phase 3.5
  laeuft pro Bereich
- **Kein Code-Signal**: Profil `none` → Phase 3.5 ueberspringen

## Phase 1.6 — Excellence-Anchor (Pflicht-Schleifstein, 3 Fragen)

**Zweck:** Die 3 Fragen, die das Qualitaets-Niveau am Tag 1 verankern. Nicht
Risk-Audit, sondern positiver Forcing-Function. Antworten werden Massstab
fuer JEDE spaetere Entscheidung im Projekt.

**Wenn die Fragen schon in Phase 0.2 mitgestellt wurden** (knappe Eingabe):
NICHT wiederholen — Antworten von dort verwenden, direkt weiter zu 1.7.
Sonst (reichhaltige Eingabe) in EINEM Block nummeriert stellen:

> **Drei Schleifstein-Fragen — werden in CONTEXT.md verankert:**
>
> 1. **Output-Vision.** Wenn das hier in Meisterklasse fertig ist — wie
>    sieht ein einziger Moment damit aus? Keine Beschreibung, ein Bild.
>    Was sieht/erlebt der User konkret?
>
> 2. **Mess-Anker.** An welchen 2-3 konkreten Werken/Produkten/Texten
>    messen wir uns? Nicht "wie Apple" — konkret: "Stripe-Docs Sorgfalt",
>    "McKee-Storytelling-Praezision", "Naval-Tweet-Kompression". Diese
>    werden Massstab fuer JEDE spaetere Entscheidung in diesem Projekt.
>
> 3. **Detail-Beweis.** Was ist das EINE Detail, das wenn es perfekt ist
>    beweist dass wir Meisterklasse erreicht haben? Eines das man
>    sehen/erleben kann — nicht "Feedback ist positiv".

**Vierte Frage, nur wenn noetig:** Zeigt die Tiefen-Pruefung eine Werkbank
mit Pruefpunkt `TODO`, die Durchlauf-Frage aus Phase 0.2 (Frage 3) im selben
Block mitstellen; die Antwort fliesst in die PROJEKT-VORSCHAU (Phase 2).

**Skip-Bedingung:** Nur wenn User explizit `--skip-anchor` mitgibt. Sonst
laeuft das IMMER — auch bei reichhaltiger Eingabe. Schleifstein ist nicht
optional. Bei `--skip-anchor` entfallen nur die Fragen: die Sektion in
CONTEXT.md wird trotzdem angelegt, mit Marker
`<!-- TODO: Excellence-Anchor — fuellen wenn klar -->` (sonst faellt Gate 4 rot).

**Wenn der User pro Frage <30 Zeichen antwortet oder "weiss nicht":**
Kurz nachfragen mit konkretem Beispiel aus aehnlichem Projekt-Typ. Bei
zweitem "weiss nicht": Sektion in CONTEXT.md anlegen mit Marker
`<!-- TODO: Excellence-Anchor — fuellen wenn klar -->` und weitermachen.
Nicht erzwingen wenn der User wirklich noch keinen Klang hat.

## Phase 1.7 — Craft-Principles vorbereiten (extrahieren aus Beschreibung)

Aus Beschreibung + Excellence-Anchor-Antworten 3-5 unverhandelbare
handwerkliche Saeulen extrahieren. Beispiele wie sowas klingt:

- "Das Buch gehoert dem Autor — jede Zeile."
- "Authentizitaet > Eleganz."
- "Ehrlichkeit ueber Feature-Reife (experimentell wird als experimentell markiert)."

Wenn aus Beschreibung+Anchor keine 3 Saeulen klar extrahierbar sind: Im
Phase-2-Bestaetigungs-Block dem User die extrahierten Kandidaten zeigen
und fragen "passt das, oder welche Saeulen sind die echten?".

## Phase 2 — Bestaetigung vor Write

```
PROJEKT-VORSCHAU
Name:                <kebab-case>
Zielort:             <pfad>
Bereiche:            <liste mit Tiefen-Marker (flach|claude|claude+sub) + Art (regal|werkbank)>
Pruefpunkte:         <pro Werkbank die eine Pruefung | TODO>
Pflicht-Files:       die 8 aus Phase 3.1 (Substanz-Trio + Pointer + README
                     + .gitignore + 2x decisions/)
Excellence-Anchor:   <output-vision (kurz) | mess-anker (kurz) | detail-beweis (kurz)>
Craft-Principles:    <3-5 extrahierte Saeulen>
Code-Tooling:        <profil oder "—">
Optionale:           <ROADMAP.md falls Phasen genannt | -->
Pruefung automatisch: <ja | nein>

Anlegen? (j/n/anpassen)
```

### Die eine Zusatzfrage vor dem Anlegen

```
Soll die Projekt-Pruefung am Ende jeder Sitzung automatisch laufen?
Bei Rot endet die Sitzung erst, wenn du repariert hast.
  [nein]  verify.sh laeuft nur, wenn du es aufrufst        (Vorgabe)
  [ja]    Stop-Hook in .claude/settings.json
```

**Vorgabe ist NEIN, und zwar bewusst:** Wer noch nie ein `spark`-Projekt
gefuehrt hat, sagt nein und schaltet spaeter um; wer weiss, was ein rotes
Gate bedeutet, sagt ja. (Warum + Belege: `references/rationale.md`)

Bei **ja** zusaetzlich `.claude/settings.json` anlegen:

```json
{
  "hooks": {
    "Stop": [
      { "hooks": [ { "type": "command",
          "command": "bash ~/.claude/skills/spark/scripts/verify.sh \".\" <code-profil>",
          "timeout": 60 } ] }
    ]
  }
}
```

Beim Schreiben `<code-profil>` durch das in Phase 1.5 erkannte Profil
ersetzen (auch `none` — die Code-Gates erscheinen dann als sichtbares SKIP).

Dazu die Grenze nennen, nicht verschweigen: Claude Code uebergeht einen Stop-Hook
nach 8 aufeinander folgenden Blockaden. Ein Riegel, kein Gefaengnis.

Bei `anpassen`: konkret fragen welche Sektion (Anchor / Principles /
Bereiche / Code).

## Phase 3 — Anlegen (Reihenfolge ist Pflicht)

### 3.0 Konflikt-Verhalten / Idempotenz (Pre-Write-Check)

**Bevor irgendwas geschrieben wird:** pro Pflicht-File pruefen ob Existenz.

| File-Typ | Wenn existiert |
|---|---|
| `AGENTS.md` / `CONTEXT.md` / `REFERENCES.md` (Haupt) | NIE ueberschreiben. Diff zeigen, fragen "merge / skip / replace" |
| `CLAUDE.md` (Root) ist bereits der 1-Zeilen-Pointer `@AGENTS.md` | Skip — schon konvertiert |
| `CLAUDE.md` (Root) traegt Substanz (Migration/Alt-Bestand) | NIE auto-konvertieren. Diff zeigen, fragen: "Inhalt nach AGENTS.md verschieben + CLAUDE.md wird Pointer?" Bei Nein: unangetastet lassen (Claude liest die Substanz-CLAUDE.md weiter; Pointer-Gate = SKIP) |
| `pyproject.toml` / `package.json` / `Cargo.toml` / `go.mod` | NIE ueberschreiben. Skip mit Hinweis "schon vorhanden" |
| `.gitignore` | Zeilenweise mergen — nur fehlende Standard-Zeilen anhaengen, bestehende unangetastet |
| `decisions/000-craft-principles.md` | Skip wenn vorhanden, nicht ueberschreiben |
| `decisions/TEMPLATE.md` | Skip wenn vorhanden |
| `README.md` | NIE ueberschreiben. Skip oder Diff anbieten |
| `.env.example` | Skip wenn vorhanden |
| Bereichs-`CLAUDE.md` in Unterordner | Skip wenn vorhanden |

**Idempotenz-Garantie:** Zweiter `/spark`-Aufruf darf keinen Schaden
anrichten. Identisches Ergebnis bei identischer Eingabe — ausser dass
existierende Files unangetastet bleiben.

**Bei Konflikten zeigen:**
```
KONFLIKT-CHECK
- CLAUDE.md traegt Substanz   → FRAGE (Inhalt → AGENTS.md + Pointer?)
- pyproject.toml existiert    → SKIP
- .gitignore existiert        → MERGE (5 fehlende Zeilen werden angehaengt)
- decisions/                  → existiert (3 ADRs drin) → behalten

Fortfahren? (j/n)
```

### 3.1 Pflicht-Files im Hauptordner

Konkrete Aufbau-Specs aller 8 Pflicht-Files (AGENTS.md, CLAUDE.md-Pointer,
CONTEXT.md, REFERENCES.md, README.md, .gitignore, decisions/TEMPLATE.md,
decisions/000-craft-principles.md) liegen in `references/file-specs.md`.

**Vor dem Schreiben dieser Files: `references/file-specs.md` lesen** und
exakt nach Spec befuellen mit Inhalt aus Beschreibung + Excellence-Anchor +
Craft-Principles.

**Das Pointer-Muster ist offiziell gedeckt — nicht "wegoptimieren".** Claude
Code liest `CLAUDE.md`, NICHT `AGENTS.md`; der `@AGENTS.md`-Import laesst
beide Werkzeuge dieselbe Quelle lesen (unter Windows Import statt Symlink).
Wer den Pointer entfernt, macht die Datei fuer Claude Code unsichtbar.

**Budget & Zeilen-Caps:** verify.sh Gate 2 ist die einzige Quelle der
Cap-Zahlen; Begruendung und Belege in `references/rationale.md`. Echte
Budget-Entlastung gibt es nur ueber `paths:`-Rules (Phase 3.2), Skills und
Hooks — nicht ueber weitere `@`-Imports (die expandieren voll).

**Bei Unsicherheit ueber Ton oder Tiefe der Inhalte:**
`references/example-run.md` lesen — ein kompletter Gold-Standard-Durchlauf
als Massstab. Nicht kopieren, kalibrieren.

### 3.2 Top-Level-Unterordner (kebab-case)

Aus Beschreibung ableiten. Pro Bereich Tiefen-Prinzip anwenden:

- Bereichs-`CLAUDE.md` (Zeilen-Cap: verify.sh Gate 2) — ein **Vertrag**,
  kein Inhaltsverzeichnis. **Vor dem Schreiben `references/file-specs.md`
  Sektion 9 lesen** und exakt nach der Form der Bereichs-Art befuellen:
  - H1 Bereichs-Name + die eine Aufgabe als Halbsatz
  - Regal: "Form jeder Datei", "Sub-Themen" (eine Zeile pro genanntem
    Unterthema, mit Pfad und einem Stichwort), "Wer aendert"
  - Werkbank: "Liest", "Ablauf", "Schreibt", "Pruefung" (genau eine)
  - Optional: "Rules fuer dieses Modul" wenn spezifisch
  - Kein Stand in der Bereichs-Datei (file-specs Sektion 2)
- KEINE `.gitkeep`-Files. Sub-Ordner bleiben leer.

**Regel haengt an einem Dateityp statt an einem Ordner?** Dann
`.claude/rules/<thema>.md` mit `paths:`-Frontmatter statt Bereichs-`CLAUDE.md`
— nur wenn der User solche Regeln nennt, nie ohne `paths:`. Was ausnahmslos
gelten muss, gehoert nach AGENTS.md: nach `/compact` kommt nur die Root-Datei
zurueck. Tabelle, Frontmatter-Form und Belege: `references/file-specs.md`
Sektion 9.

### 3.3 Optional (du entscheidest pro Projekt, nicht fragen)

- ROADMAP.md → wenn User "Phase", "Meilenstein", "Roadmap", "Sprint" nutzt
- PLAN.md → wenn konkreter Start-Plan angedeutet
- Eigene CONTEXT.md im Unterordner → nur wenn dort eigene Stakeholder

Im Zweifel: weglassen.

## Phase 3.5 — Code-Tooling-Skelett (nur wenn Code-Profil ≠ none)

Konkrete Skelett-Specs pro Sprach-Profil (Python, Node-TS, Node, Rust, Go,
Hybrid) liegen in `references/code-profiles.md`.

**Bei Code-Profil aktiv: `references/code-profiles.md` lesen** und
entsprechendes Profil-Set anlegen. Idempotenz und Konflikt-Verhalten folgen
Phase 3.0 (existierende Configs NIE ueberschreiben); Tool-Init/Dependencies/
CI-Verbote stehen in den Anti-Patterns (unten, einzige Quelle).

## Phase 4 — Quality-Gates (kein FAIL; WARN ist Hinweis)

### 4.1 Mechanische Gates — Verifier-Script (deterministisch)

```
bash ~/.claude/skills/spark/scripts/verify.sh "<projekt-pfad>" [<code-profil>]
```

Das Script ist die einzige Quelle der mechanischen Gates — was es prueft,
steht in seinen Gate-Ueberschriften; die Zahlen (Zeilen-Caps, Env-Overrides)
stehen NUR dort. Ergebnis pro Gate: PASS/WARN/FAIL/SKIP — WARN ist Hinweis,
kein Stopper; FAIL stoppt Phase 4.5. Ohne Code-Profil laufen die Code-Gates
als SKIP — bei Code-Projekten das Profil immer mitgeben. Opt-in: eine
`.spark-frische`-Tabelle macht den Frischetest pro Living-Doc praezise
(`references/file-specs.md` Sektion 8).

Script-Output im Chat zeigen. **Wenn das Script fehlt oder crasht:**
fail-loud melden und die Gate-Ueberschriften im Script als manuelle
Checkliste durchgehen — kein stilles Skippen.

### 4.2 Semantische Gates (LLM-Check, Script kann sie nicht pruefen)

- Genannte Unterthemen aus Beschreibung sind alle in der Struktur sichtbar
  (Mapping-Check: pro Unterthema ein Eintrag)
- IMPORTANT-Sektion ≤ 3 Regeln. Die `.env`-Pflicht-Zeile NUR bei Code-Profil
  ≠ none oder wenn Secrets/APIs vorkommen — bei reinen Doku-/Wissensprojekten
  entfaellt sie (kein Noise)
- Bei Code-Profil: README-Setup-Sektion hat ausfuehrbare Befehle
  (keine `<...>`-Platzhalter)

Bei Fehlschlag: konkrete Stelle + Fix zeigen, Phase 4.5 NICHT starten.

### 4.3 Kaltstart-Probe (frischer Subagent, Pflicht)

Eigene Pruefungen gehen den Weg des Autors. Deshalb EIN frischer Subagent,
der nur den Projektpfad kennt. **Vor dem Start `references/file-specs.md`
Sektion 10 lesen** — dort stehen sein Auftrag (fuenf Punkte), das
Ausgabe-Limit und was bei einem Befund geschieht.

## Phase 4.5 — Auto-Review AGENTS.md (Pflicht)

```
Skill(skill: "claudemd-optimize", args: "<forward-slash-pfad-zur-AGENTS.md>")
```

Immer den AGENTS.md-Pfad uebergeben, NIE die Pointer-CLAUDE.md (die hat
nur eine Zeile — das Review liefe leer).

Pfad-Normalisierung: Backslashes durch Forward-Slashes ersetzen.

Output parsen: Anzahl Befunde + Top 3 in einem Satz. Vollstaendiger Report
intern halten fuer optionale Volltext-Ausgabe.

**Fail-loud bei Problemen:** Skill-Tool-Call fehl → manueller Befehl
`/claudemd-optimize <pfad>` zeigen. Kein Inline-Fallback-Review.
**Kein Auto-Fix.** User entscheidet ob er Vorschlaege anwendet.

## Phase 5 — Abschluss-Output

```
Projekt angelegt: <absoluter Pfad>

BAUM (2 Ebenen tief)
<projekt>/
  AGENTS.md
  CLAUDE.md          (Pointer: @AGENTS.md)
  CONTEXT.md
  REFERENCES.md
  README.md
  .gitignore
  decisions/
    TEMPLATE.md
    000-craft-principles.md
  <bereich1>/
    CLAUDE.md
    <sub-thema>/
  <bereich2>/

MAPPING (User-Unterthema → Ort)
- <unterthema-1>  →  <bereich>/<ort>
- <unterthema-2>  →  <bereich>/<ort>

EXCELLENCE-ANCHOR (in CONTEXT.md verankert)
- Output-Vision: <kurz>
- Mess-Anker:    <kurz>
- Detail-Beweis: <kurz>

CRAFT-PRINCIPLES (in decisions/000-craft-principles.md)
- <Saeule 1>
- <Saeule 2>
- <Saeule 3>

Annahmen (max 3, nur falls riskant):
- <annahme>

Code-Tooling: <profil + Liste angelegter Configs, oder "—">

Konflikt-Check: <skipped 2 files | clean>

Kaltstart-Probe: <5/5 | Befunde mit Pfad | "selbst geprueft, kein frischer Blick">

Review AGENTS.md: <N Hinweise. Top 3 oder "sauber">
Vollstaendigen Report sehen? (j/n)

Naechster Schritt fuer dich:
1. In der ersten Session `/context` laufen lassen: steht CLAUDE.md unter
   **Memory files**? Wenn nein, stimmt Ablageort oder Import nicht —
   diese eine Messung ersetzt jede Annahme.
2. Excellence-Anchor in CONTEXT.md reviewen — passen die 3 Antworten noch?
3. Craft-Principles in decisions/000 reviewen — sind das die echten Saeulen?
4. CONTEXT.md "Aktueller Stand" — erster Satz nach Tag-1
5. <bei Code-Profil: Setup-Befehl aus README ausfuehren>

Git: Soll ich git init + Initial-Commit ("init: <name>") jetzt machen? (j/n)

Brauchst du jetzt einen Fahrplan (Requirements + Phasen + Roadmap)?
Dann `/prompt` fuer den ersten Auftrag, `/konzept` fuer die Denkarbeit,
`/route` fuer den Bau. Nicht Pflicht.
```

**git-init-Frage:** nur im Neu-Modus stellen. Bei `j` ausfuehren
(`git init`, dann die eben angelegten Dateien mit expliziten Pfaden stagen —
`git add AGENTS.md CLAUDE.md <weitere angelegte Pfade>` — und
`git commit -m "init: <name>"`; `git add .` blockt der safety-guard-Hook), bei `n` den
Befehl als Anleitung stehen lassen. Im Migrations-Modus NIE — bestehendes
Repo/Historie nicht anfassen, Frage entfaellt komplett.

## Anti-Patterns (vermeiden)

- Platzhalter-Reste `<...>` stehen lassen (ausser bewusste TODO-Marker)
- IMPORTANT-Sektion mit >3 Regeln (Inflation)
- File-Beschreibungen statt Themen-Anker in Bereichs-CLAUDE.md
- Stand an zwei Stellen fuehren, Zaehlungen abschreiben (file-specs Sektion 2)
- Werkbank-Pruefung erfinden statt TODO-Marker (file-specs Sektion 9)
- Kaltstart-Probe skippen oder selbst schoenlesen (Phase 4.3)
- `.gitkeep` anlegen
- 7 Einzelfragen-Interview wenn Eingabe schon reicht
- Auto-Review skippen (Phase 4.5 ist Pflicht ausser bei Phase-4-Fehler)
- **Excellence-Anchor skippen** — laeuft IMMER; `--skip-anchor` ueberspringt
  nur die Fragen, die CONTEXT.md-Sektion entsteht mit TODO-Marker
- **Craft-Principles weglassen** — Pflicht-File `decisions/000-craft-principles.md`
- **Bestehende Files ueberschreiben** — siehe Phase 3.0 Konflikt-Verhalten
- Mehrere `.gitignore` — genau EINS im Root, auch bei hybrid (das Root-File
  sammelt alle Sprach-Ignores, keine eigenen in Sprach-Ordnern). Diese Zeile
  ist die einzige Quelle der Regel — file-specs/code-profiles verweisen hierher
- Spekulative Bereiche/Ordner anlegen die der User nicht genannt hat
- Tiefen-Pruefung-Output >8 Zeilen aufblaehen
- Tool-Init ausfuehren (`npm install`, `uv sync`, `cargo build`)
- Dependencies pre-waehlen — User entscheidet
- CI-Workflows erzeugen — User entscheidet ob/wann
- **Risk-Framing** (Pre-Mortem, "was kann schiefgehen", riskanteste Annahmen)
  — `/spark` ist Schleifstein, nicht Risk-Audit. Excellence-Anchor stellt
  positive Forcing-Fragen ueber die Spitze, nicht ueber die Falle.

## ABBRUCH-Kriterien

Wenn aus der Beschreibung NICHT erkennbar ist *was* gebaut wird, *fuer wen*,
oder *welche Tools* relevant sind: NICHTS anlegen. Konkrete Rueckfragen-Liste
in einem nummerierten Block. Erst nach Klaerung weiterarbeiten.
Ein explizites "keine Tools" ist eine gueltige Antwort — kein Abbruch.

Wenn die Sache in einen einzelnen Befehl oder Skill passt (ein Ablauf, kein
wachsender Bestand): das sagen und kein Projekt anlegen — sonst Kulisse.

Wenn ein Bereich Unterthemen hat und du nicht entscheiden kannst ob nur
Bereichs-CLAUDE.md oder zusaetzlich Sub-Ordner: NICHT raten. Frag in der
Rueckfragen-Liste welche Variante.

Wenn bei Code-Profil mehrere Sprachen genannt sind aber unklar ist welche
Top-Level-Ordner welche Sprache bekommt: NICHT raten. Frag konkret.

Wenn Excellence-Anchor-Antworten zweimal "weiss nicht" sind: nicht erzwingen.
TODO-Marker setzen, weiterarbeiten — der Anchor wird nachgereicht wenn der
User Klang findet.
