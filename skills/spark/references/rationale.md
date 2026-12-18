# Begruendungen & Belege — Spark

Lazy geladen. Hier steht das WARUM hinter Regeln, die in SKILL.md,
references/ oder verify.sh nur als Anweisung stehen. Wer eine Regel
aendert, zieht den zugehoerigen Eintrag mit.

## Stop-Hook-Vorgabe ist NEIN (Phase 2)

Herkunft: ADR 0006 D, Projekt "Claude Code richtig nutzen", 13.08.2026.
Die erste Fassung machte den Hook zur Vorgabe; korrigiert, weil am 15.08.
fuenf Anfaenger im Coaching ihr erstes spark-Projekt anlegen und den Riegel
danach allein gehabt haetten. Ein Riegel, den man nicht bestellt hat, trifft
einen Tage spaeter, allein, mit einer Meldung, die man nicht einordnen kann.

Grenze des Riegels: Claude Code uebergeht einen Stop-Hook nach 8
aufeinander folgenden Blockaden. Beleg:
best-practices.md#give-claude-a-way-to-verify-its-work ("As a deterministic gate").

## Pointer-Muster AGENTS.md + CLAUDE.md (Phase 3.1)

Beleg: code.claude.com/docs/en/memory#agents-md, geprueft 2026-08-13.
Anthropic empfiehlt fuer Repos mit AGENTS.md ausdruecklich eine CLAUDE.md,
die sie importiert. Unter Windows Import statt Symlink (Symlink braucht
Admin-Rechte oder Developer Mode).

Budget-Rechnung ehrlich halten: Der Import spart keinen Kontext — er wird
beim Launch vollstaendig expandiert. AGENTS.md + CLAUDE.md-Pointer kosten
zusammen so viel wie eine einzige Datei gleicher Laenge. Der Gewinn ist
Werkzeug-Unabhaengigkeit und Ordnung, nicht Budget.

## Zeilen-Caps zweistufig (verify.sh Gate 2 = einzige Quelle der Zahlen)

Anthropics Zielmarke sind unter 200 Zeilen pro Instruktionsdatei.
Beleg: memory.md#write-effective-instructions ("target under 200 lines per
CLAUDE.md file") + #import-additional-files.

spark prueft zweistufig: Richtwert (WARN, kein Stopper) und hartes Cap
(FAIL). AGENTS.md expandiert CONTEXT.md und REFERENCES.md mit; die Summe
der drei bleibt mit dem harten Cap unter Anthropics Marke. Ein starres
60er-FAIL zwang dazu, echte Substanz zu streichen (Chronicle 28.08.2026) —
ein Gate, das man nur durch Weglassen von Wahrem besteht, erzieht zum
Kuerzen an der falschen Stelle. Env-Overrides fuer Sonderfaelle:
SPARK_INSTR_HARD, SPARK_BEREICH_HARD.

## Was spark vom ICM-Architect uebernommen hat (16.12.2026)

Quelle: Skill `icm-architect` (github.com/RinDig/icm-architect, MIT),
Methode "Interpretable Context Methodology" (Van Clief & McDermott,
arXiv:2603.16021). Gelesen: SKILL.md, alle Referenzen, alle Vorlagen.
Uebernommen sind Prinzipien in eigenen Worten, kein Text und kein Code.
Befundprojekt fuer alle Belege unten: Master-Coach, gemessen am 16.12.2026.

Die Arbeitsteilung: spark baut das Haus und setzt den Qualitaetsmassstab
(Excellence-Anchor, Craft-Principles). ICM beschreibt, wie Arbeit durch das
Haus laeuft und wo sie anhaelt. Sparks Gates pruefen das Geruest; ICMs
Pruefungen gehoeren zur Arbeit. Das war die Luecke.

### Bereichs-Datei als Vertrag (file-specs Sektion 9)

ICM-Regel: "Every working folder has a contract" — liest, tut, schreibt,
wird so geprueft. Sparks Bereichs-Datei war ein Inhaltsverzeichnis plus
"Naechste Schritte". Im Befundprojekt hatte `erfahrungen/CLAUDE.md` Regeln,
aber keine Angabe, was der Schritt liest, schreibt und woran er geprueft
wird. Zwei Formen statt einer, weil ICM selbst trennt: Regal (shelf,
"factory") und Werkbank (stage, "product").

### Ein Zuhause fuer den Stand (file-specs Sektion 1 und 2)

ICM-Regel: "One home per fact" und "Status lives on disk". Sparks Spec
verlangte den Stand doppelt: "Aktueller Fokus" in AGENTS.md und "Aktueller
Stand" in CONTEXT.md, dazu "Naechste Schritte" je Bereich. Im Befundprojekt
war CONTEXT.md vier Tage nach dem letzten Update unwahr: es nannte
"17 Wissens-Entwuerfe, noch keine echte Sitzung", auf der Platte lagen 19
Dateien und 3 Sitzungs-Eintraege (gemessen). Die beiden anderen
Stand-Stellen trugen dasselbe alte Datum; ob sie noch stimmten, wurde nicht
geprueft — genau das ist der Preis von drei Stellen. Der Fehler lag in der
Spec, nicht in der Bedienung.

### Wegweiser nach Anlass statt Dokument-Index (file-specs Sektion 1)

ICM-Vorlage `entry.md`: "Route by what just happened" — If / Go to / Then
stop at. Ein Ordner-Index sagt, was wo liegt; ein Wegweiser sagt, was man
jetzt liest und wo man anhaelt. Im Befundprojekt war die Sektion "Rollen"
schon so gebaut und trug die Arbeit; der Dokument-Index daneben wiederholte
nur die Ordnernamen.

### "Regel ja, Nutzlast nein" — bewusst weicher als ICM

ICM verlangt, dass die Einstiegsdatei nur routet. Das uebernehmen wir NICHT
ganz: In Claude Code kommt nach `/compact` nur die Wurzel-Datei zurueck;
Regeln, die ausnahmslos gelten, muessen dort stehen. Uebernommen ist die
Trennung von Regel und Beleg ("the catalog holds no books"). Im
Befundprojekt hatte AGENTS.md 76 Zeilen, darunter ein langer Absatz zur
Herkunft zweier Namen.

### Durchlauf-Frage statt Taetigkeiten-Frage (SKILL.md Phase 0.2)

ICM, Build mode Schritt 1: "Walk me through one run, start to finish. Where
do you stop and check something before continuing?" — "Their pauses become
stage boundaries." Die alte Frage nach "2-5 Taetigkeiten" lieferte eine
Liste ohne Reihenfolge und ohne Pruefpunkte. Die neue liefert beides bei
gleicher Fragenzahl. Bei reichhaltiger Eingabe entfallen die Basis-Fragen;
damit dort trotzdem Pruefpunkte entstehen, kommt die Frage dann als vierte
in den Block von Phase 1.6 (Befund des Prompt-Audits vom 16.12.2026). Kein Risk-Framing: gefragt wird, wo der User ohnehin
hinschaut, nicht, was schiefgehen kann.

### Gate 8 "Text gegen Platte" nur als WARN (verify.sh)

ICM erzeugt Listen per Skript (`_index.md`, "never hand-edited"). Wir
pruefen die handgeschriebene Liste stattdessen: die Stichworte pro Datei
sind Wortwahl des Users und sollen nicht aus einem Skript kommen. Beim
ersten Lauf fand das Gate im Befundprojekt zwei Dateien, die in keiner
Liste standen (`coaching/gelerntes.md`, `persoenlich/NACHBEREITUNG.md`).
WARN statt FAIL, weil verify.sh in bestehenden Projekten als Stop-Hook
laeuft: ein neues Gate darf dort keine Sitzung blockieren.

### Kaltstart-Probe (SKILL.md Phase 4.3)

ICM "walk test": "Walk it cold, as an agent with no memory." Phase 4.5
prueft den Text der AGENTS.md; die Probe prueft, ob man sich zurechtfindet.
Frischer Subagent statt Selbstpruefung, weil der Autor seine eigene Struktur
immer versteht.

### Bewusst nicht uebernommen

- Ordner-Vertrag unter dem Namen `CONTEXT.md` — Claude Code laedt in
  Unterordnern `CLAUDE.md` von selbst, `CONTEXT.md` nicht.
- Nummerierte Stufen-Ordner, `check.md`-Dateien, 8.000-Token-Grenze pro
  Schritt — gebaut fuer automatische Schrittketten; spark-Projekte haben
  keine.
- Umbau-Modus (verschiebt Dateien) und die Python-Skripte (`viz.py` laedt
  Code aus dem Netz).
- Noch offen, eigener Schritt: "Knowledge bundle from sources" — Rohtexte
  unveraendert ablegen, jedes Zitat mit Quelle und Stelle, Pruefung per
  Skript. Fuer Projekte, deren Inhalt die Worte einer Person sind.

## paths:-Rules und Lade-Mechanik (Phase 3.2)

Beleg: code.claude.com/docs/en/memory#path-specific-rules +
#how-claude-md-files-load, geprueft 2026-08-13.
