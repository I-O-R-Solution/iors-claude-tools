#!/usr/bin/env bash
# Spark Quality-Gate-Verifier — deterministische Pruefung der Phase-4-Gates.
# Aufruf: verify.sh <projekt-pfad> [code-profil]
#   code-profil: python | node | node-ts | rust | go | hybrid | none (optional)
# Exit 0 = alle Gates PASS/WARN/SKIP, Exit 1 = mindestens ein FAIL, Exit 2 = Aufruf-Fehler.
# WARN ist ein Signal, kein Stopper - es aendert den Exit-Code nicht.

set -u

ROOT="${1:-}"
PROFILE="${2:-none}"

if [ -z "$ROOT" ] || [ ! -d "$ROOT" ]; then
  echo "USAGE: verify.sh <projekt-pfad> [code-profil]" >&2
  echo "FEHLER: Projekt-Pfad fehlt oder ist kein Ordner: '$ROOT'" >&2
  exit 2
fi

FAILS=0
PASSES=0
SKIPS=0
WARNS=0

pass() { echo "PASS  $1"; PASSES=$((PASSES+1)); }
fail() { echo "FAIL  $1"; [ -n "${2:-}" ] && echo "      -> $2"; FAILS=$((FAILS+1)); }
skip() { echo "SKIP  $1 — $2"; SKIPS=$((SKIPS+1)); }
warn() { echo "WARN  $1"; [ -n "${2:-}" ] && echo "      -> $2"; WARNS=$((WARNS+1)); }

# --- Instruktionsdatei bestimmen -----------------------------------------
# Neu-Standard: AGENTS.md traegt die Substanz, CLAUDE.md ist der 1-Zeilen-
# Pointer "@AGENTS.md". Unkonvertierter (Migrations-)Bestand: CLAUDE.md
# traegt die Substanz — dann laufen die Substanz-Gates auf CLAUDE.md und
# AGENTS.md-/Pointer-Gates werden SKIP, nicht FAIL.
POINTER_OK=0
CLAUDE_SUBSTANZ=0
if [ -f "$ROOT/CLAUDE.md" ]; then
  # Whitespace trimmen: "@AGENTS.md " (Trailing-Space) ist ein Pointer, kein Substanz-File
  POINTER_CONTENT=$(tr -d '\r' < "$ROOT/CLAUDE.md" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//' | grep -v '^$' || true)
  if [ "$POINTER_CONTENT" = "@AGENTS.md" ]; then POINTER_OK=1; else CLAUDE_SUBSTANZ=1; fi
fi
if [ -f "$ROOT/AGENTS.md" ]; then
  INSTR="AGENTS.md"
elif [ "$CLAUDE_SUBSTANZ" -eq 1 ]; then
  INSTR="CLAUDE.md"
else
  INSTR="AGENTS.md"
fi

# --- Gate 1: Pflicht-Files existieren -----------------------------------
REQUIRED="CLAUDE.md CONTEXT.md REFERENCES.md README.md .gitignore decisions/TEMPLATE.md decisions/000-craft-principles.md"
MISSING=""
for f in $REQUIRED; do
  [ -f "$ROOT/$f" ] || MISSING="$MISSING $f"
done
# AGENTS.md ist Pflicht — ausser auf unkonvertiertem Bestand (Substanz-CLAUDE.md)
if [ ! -f "$ROOT/AGENTS.md" ] && [ "$CLAUDE_SUBSTANZ" -ne 1 ]; then
  MISSING="$MISSING AGENTS.md"
fi
if [ -z "$MISSING" ]; then
  if [ -f "$ROOT/AGENTS.md" ]; then
    pass "Pflicht-Files (8/8 vorhanden)"
  else
    pass "Pflicht-Files (7/7 — unkonvertierter Bestand, Substanz in CLAUDE.md)"
  fi
else
  fail "Pflicht-Files" "fehlend:$MISSING"
fi

# --- Gate 2: Zeilen-Caps -------------------------------------------------
# Zwei Stufen (29.08.2026): Richtwert = WARN (Signal), hartes Cap = FAIL.
# Grund: ein starres 60er-FAIL zwang dazu, Substanz zu streichen, die genau
# dorthin gehoert - ein Gate, das man nur durch Weglassen von Wahrem besteht,
# erzieht zum Kuerzen an der falschen Stelle. Anthropics Zielmarke ist
# "unter 200 Zeilen pro Instruktionsdatei"; AGENTS.md expandiert zusaetzlich
# CONTEXT.md und REFERENCES.md, deshalb liegt das harte Cap bei 120 - die
# Summe der drei bleibt damit unter Anthropics Marke.
# Fuer Sonderfaelle per Env ueberschreibbar: SPARK_INSTR_HARD, SPARK_BEREICH_HARD.
INSTR_SOFT=60
INSTR_HARD="${SPARK_INSTR_HARD:-120}"
BEREICH_SOFT=40
BEREICH_HARD="${SPARK_BEREICH_HARD:-80}"
if [ -f "$ROOT/$INSTR" ]; then
  LINES=$(grep -c '' < "$ROOT/$INSTR")  # zaehlt auch eine letzte Zeile ohne End-Newline (wc -l nicht)
  if [ "$LINES" -le "$INSTR_SOFT" ]; then
    pass "$INSTR Zeilen-Cap ($LINES/$INSTR_SOFT)"
  elif [ "$LINES" -le "$INSTR_HARD" ]; then
    warn "$INSTR ueber Richtwert ($LINES/$INSTR_SOFT, hartes Cap $INSTR_HARD)" \
      "pruefen ob Teile nach CONTEXT.md, REFERENCES.md oder eine Bereichs-CLAUDE.md gehoeren"
  else
    fail "$INSTR Zeilen-Cap" "$LINES Zeilen, erlaubt $INSTR_HARD"
  fi
fi

# Bereichs-Dateien bleiben bewusst CLAUDE.md (Codex-Verhalten bei
# verschachtelten AGENTS.md ungeprueft) — NICHT auf AGENTS.md umstellen.
BEREICH_FAIL=0
BEREICH_WARN=0
BEREICH_COUNT=0
while IFS= read -r f; do
  BEREICH_COUNT=$((BEREICH_COUNT+1))
  L=$(grep -c '' < "$f")
  if [ "$L" -gt "$BEREICH_HARD" ]; then
    fail "Bereichs-CLAUDE.md Zeilen-Cap" "$f: $L Zeilen, erlaubt $BEREICH_HARD"
    BEREICH_FAIL=1
  elif [ "$L" -gt "$BEREICH_SOFT" ]; then
    warn "Bereichs-CLAUDE.md ueber Richtwert" \
      "$f: $L Zeilen, Richtwert $BEREICH_SOFT, hartes Cap $BEREICH_HARD"
    BEREICH_WARN=1
  fi
done < <(find "$ROOT" -mindepth 2 -name "CLAUDE.md" \
  -not -path "*/node_modules/*" -not -path "*/.git/*" \
  -not -path "*/target/*" -not -path "*/.venv/*" 2>/dev/null)
if [ "$BEREICH_FAIL" -eq 0 ] && [ "$BEREICH_WARN" -eq 0 ]; then
  pass "Bereichs-CLAUDE.md Zeilen-Caps ($BEREICH_COUNT geprueft)"
fi

# --- Gate 3: Platzhalter-Scan (nur Spark-Files, rekursiv) ----------------
# Ausnahmen: decisions/TEMPLATE.md (Platzhalter sind dort Spec),
#            Zeilen mit <!-- (bewusste TODO-/Kommentar-Marker),
#            Backtick-Bereiche (siehe unten).
# Iteration zeilenweise (while read), nie per Word-Splitting — Pfade mit
# Leerzeichen zerfallen sonst und das Gate meldet PASS ohne zu pruefen.
#
# BACKTICK-AUSNAHME (13.08.2026, ADR 0005 im Projekt "Claude Code richtig nutzen"):
#   Ein Namensmuster in Code-Auszeichnung ist Dokumentation, kein vergessener Rest.
#   Ohne diese Zeile meldete das Gate dort dauerhaft vier Treffer — `<quelle>.md`,
#   `<url>.md`, `<kurz-id>`, `<workspace>` — allesamt absichtlich so geschrieben.
#   Ein Gate, das unvermeidbar rot bleibt, wird nicht gelesen, sondern ueberblaettert;
#   danach faellt auch der echte Treffer nicht mehr auf. Denselben Preis hat
#   hooks/state-byte-gate.sh schon einmal bezahlt (ROUTE_STATE_GATE=off).
PLACEHOLDER_HITS=""
while IFS= read -r f; do
  [ -f "$f" ] || continue
  HITS=$(sed 's/`[^`]*`/CODE/g' "$f" 2>/dev/null \
         | grep -nE '<[a-zA-Z][a-zA-Z0-9 _./-]*>' | grep -v '<!--' || true)
  if [ -n "$HITS" ]; then
    PLACEHOLDER_HITS="$PLACEHOLDER_HITS
$f:
$HITS"
  fi
done < <(
  printf '%s\n' "$ROOT/AGENTS.md" "$ROOT/CLAUDE.md" "$ROOT/CONTEXT.md" \
    "$ROOT/REFERENCES.md" "$ROOT/README.md" \
    "$ROOT/decisions/000-craft-principles.md"
  find "$ROOT" -mindepth 2 -name "CLAUDE.md" \
    -not -path "*/node_modules/*" -not -path "*/.git/*" 2>/dev/null
)
if [ -z "$PLACEHOLDER_HITS" ]; then
  pass "Platzhalter-Scan (keine <...>-Reste)"
else
  fail "Platzhalter-Scan" "Reste gefunden:$PLACEHOLDER_HITS"
fi

# --- Gate 4: CONTEXT.md Frontmatter + Excellence-Anchor ------------------
if [ -f "$ROOT/CONTEXT.md" ]; then
  HEAD10=$(head -n 10 "$ROOT/CONTEXT.md")
  if printf '%s' "$HEAD10" | head -n 1 | grep -q '^---$' \
     && printf '%s\n' "$HEAD10" | grep -q '^last_updated:' \
     && printf '%s\n' "$HEAD10" | grep -q '^review_after_days:'; then
    pass "CONTEXT.md Frontmatter (last_updated + review_after_days)"
  else
    fail "CONTEXT.md Frontmatter" "erwartet YAML-Block mit last_updated + review_after_days am Datei-Anfang"
  fi
  if grep -qi 'Excellence-Anchor' "$ROOT/CONTEXT.md"; then
    pass "CONTEXT.md Sektion Excellence-Anchor"
  else
    fail "CONTEXT.md Sektion Excellence-Anchor" "Sektion fehlt (gefuellt oder mit TODO-Marker Pflicht)"
  fi
fi

# --- Gate 5: Living-Doc-Anker + Craft-Principles-Verweis -----------------
# Anker (spark:living-doc / spark:craft) statt Literal-Satz — der Wortlaut
# darf umformuliert werden, ohne das Gate zu brechen. Legacy-Fallback:
# unkonvertierte Bestaende haben noch den woertlichen Satz.
if [ -f "$ROOT/$INSTR" ]; then
  if grep -q 'spark:living-doc' "$ROOT/$INSTR" || grep -q 'CONTEXT.md ist Living-Doc' "$ROOT/$INSTR"; then
    pass "$INSTR Living-Doc-Vertrag (Anker oder Legacy-Zeile)"
  else
    fail "$INSTR Living-Doc-Vertrag" "Anker '<!-- spark:living-doc -->' fehlt"
  fi
  if grep -q 'spark:craft' "$ROOT/$INSTR" || grep -q '000-craft-principles' "$ROOT/$INSTR"; then
    pass "$INSTR Craft-Principles-Verweis"
  else
    fail "$INSTR Craft-Principles-Verweis" "Anker '<!-- spark:craft -->' oder Verweis auf decisions/000-craft-principles.md fehlt"
  fi
fi

# --- Gate 5b: CLAUDE.md-Pointer-Integritaet ------------------------------
# Neu-Standard: CLAUDE.md besteht (nach CR- und Leerzeilen-Strip) aus genau
# "@AGENTS.md". Unkonvertierter Migrations-Bestand: SKIP, nicht FAIL.
if [ -f "$ROOT/AGENTS.md" ] && [ -f "$ROOT/CLAUDE.md" ]; then
  if [ "$POINTER_OK" -eq 1 ]; then
    pass "CLAUDE.md-Pointer (exakt @AGENTS.md)"
  else
    fail "CLAUDE.md-Pointer" "CLAUDE.md muss aus genau '@AGENTS.md' bestehen — Substanz gehoert in AGENTS.md"
  fi
elif [ "$CLAUDE_SUBSTANZ" -eq 1 ]; then
  skip "CLAUDE.md-Pointer" "unkonvertierter Bestand (Migration) — Konvertierung nicht erzwungen"
fi

# --- Gate 6: Craft-Principles ≥3 Saeulen (oder TODO-Marker) --------------
CP="$ROOT/decisions/000-craft-principles.md"
if [ -f "$CP" ]; then
  SAEULEN=$(grep -cE '^ *[0-9]+\.' "$CP" || true)
  if [ "$SAEULEN" -ge 3 ]; then
    pass "Craft-Principles ($SAEULEN Saeulen)"
  elif grep -q '<!-- TODO' "$CP"; then
    pass "Craft-Principles (TODO-Marker gesetzt, bewusst offen)"
  else
    fail "Craft-Principles" "nur $SAEULEN nummerierte Saeulen, erwartet ≥3 oder TODO-Marker"
  fi
fi

# --- Gate 6b: Frischetest der Living-Docs -------------------------------
# WARUM (13.08.2026, ADR 0006 im Projekt "Claude Code richtig nutzen"):
#   Gate 5 prueft, dass der Living-Doc-VERTRAG in AGENTS.md dasteht. Ob er
#   EINGEHALTEN wird, prueft bisher nichts. Im Projekt, das diesen Befund erhoben
#   hat, sind an EINEM Tag vier Dokumente unwahr geworden, waehrend der Vertrag
#   korrekt dastand: CONTEXT.md behauptete stundenlang, es gebe keine
#   Anthropic-Quelle, waehrend zwei Doku-Seiten danebenlagen. Jede Reparatur hing
#   daran, dass ein Mensch zufaellig hinsah.
#
# WIE: Eine Datei `.spark-frische` im Projekt-Root, je Zeile "doc|glob glob …".
#   Fehlt sie, gilt der Vorgabe-Eintrag CONTEXT.md gegen die ueblichen Inhaltsorte.
#   Kommentar- und Leerzeilen werden uebersprungen.
#
# ZUSAGE UND GRENZE: Geprueft wird der Zeitstempel, nicht die Wahrheit. Wer ein
#   Living-Doc anfasst, ohne es zu lesen, kommt durch — die Zusage lautet
#   "du hast hingesehen", nicht "es stimmt". Weitere Blindstellen:
#   - nach `git checkout` setzt git die mtime neu; einmalig falsch gruen ODER rot
#   - parallele Sitzungen: "veraltet" ist nicht von "zweite Sitzung schreibt
#     gerade" zu trennen (belegt 13.08.2026, 21:26-21:28 Uhr). Keine Toleranz
#     einbauen — sie entschaerft das Gate fuer genau den Fall, fuer den es da ist.
#
# `find -newer` statt `stat` pro Datei: EIN Prozess je Living-Doc statt rund 150.
# Auf Windows kostet jeder Prozessstart spuerbar (17 s gegen 8 s, gemessen).
# KARENZ (SPARK_FRISCHE_KARENZ, Vorgabe 5 Minuten): Eine Datei, die vor Sekunden
#   geschrieben wurde, ist nicht "veraltet", sondern "gerade in Arbeit". Ohne diese
#   Unterscheidung blockte das Tor im Befundprojekt zweimal grundlos, waehrend eine
#   zweite Sitzung am selben Ordner schrieb. Die Karenz VERZOEGERT die Pruefung, sie
#   schwaecht sie nicht: was jetzt in Karenz steht, ist beim naechsten Lauf faellig.
#   Uebersprungenes wird gemeldet — eine stille Kuerzung waere schlimmer als der
#   Fehlalarm.
FRISCHE_KARENZ="${SPARK_FRISCHE_KARENZ:-5}"
FRISCHE_BAD=""
FRISCHE_KARENZ_LISTE=""
FRISCHE_DOCS=0
frische_pruefen() {
  local DOC="$1" DEPS="$2" NEWER FRISCH
  [ -f "$ROOT/$DOC" ] || return 0
  FRISCHE_DOCS=$((FRISCHE_DOCS+1))
  # shellcheck disable=SC2086  # $DEPS soll ausdruecklich glob-expandiert werden
  # Karenz ist ein FENSTER, kein Halbstrahl: von "vor $FRISCHE_KARENZ Minuten" bis
  # "jetzt". Ohne die obere Grenze faellt ein Zeitstempel aus der ZUKUNFT in die Karenz
  # und wird nie geprueft. Ein Datum in der Zukunft ist kaputte Metadatei, nicht
  # "in Arbeit". (Gefunden 14.08.2026 durch die Gegenprobe des Befundprojekts.)
  NEWER=$(cd "$ROOT" && find $DEPS -type f -newer "$DOC" \
            \( ! -newermt "-$FRISCHE_KARENZ minutes" -o -newermt "now" \) 2>/dev/null \
          | grep -vxF "$DOC" | head -1)
  [ -n "$NEWER" ] && FRISCHE_BAD="$FRISCHE_BAD
      $DOC ist aelter als $NEWER"
  # shellcheck disable=SC2086
  FRISCH=$(cd "$ROOT" && find $DEPS -type f -newer "$DOC" \
           -newermt "-$FRISCHE_KARENZ minutes" ! -newermt "now" 2>/dev/null \
           | grep -vxF "$DOC" | head -3)
  [ -n "$FRISCH" ] && FRISCHE_KARENZ_LISTE="$FRISCHE_KARENZ_LISTE
      $DOC: $(printf '%s' "$FRISCH" | tr '\n' ' ')"
  return 0
}

if [ -f "$ROOT/.spark-frische" ]; then
  while IFS='|' read -r DOC DEPS; do
    case "${DOC:-}" in ''|\#*) continue ;; esac
    frische_pruefen "$DOC" "${DEPS:-}"
  done < "$ROOT/.spark-frische"
else
  frische_pruefen "CONTEXT.md" "*.md */*.md */*/*.md"
fi

if [ "$FRISCHE_DOCS" -eq 0 ]; then
  skip "Frischetest Living-Docs" "kein Living-Doc gefunden"
elif [ -z "$FRISCHE_BAD" ]; then
  pass "Frischetest Living-Docs ($FRISCHE_DOCS geprueft)"
else
  fail "Frischetest Living-Docs" "Gegenstand geaendert, Dokument nicht:$FRISCHE_BAD"
fi
if [ -n "$FRISCHE_KARENZ_LISTE" ]; then
  echo "HINW  Frischetest in Karenz (<$FRISCHE_KARENZ Min, gerade geschrieben — beim naechsten Lauf faellig):$FRISCHE_KARENZ_LISTE"
fi

# --- Gate 7: Code-Profil (nur wenn Profil ≠ none) ------------------------
# Validierung liest per stdin — vermeidet Pfad-Probleme (Git-Bash vs. Windows)
json_valid() {
  if command -v node >/dev/null 2>&1; then
    node -e "JSON.parse(require('fs').readFileSync(0,'utf8'))" < "$1" >/dev/null 2>&1 && return 0 || return 1
  elif command -v python >/dev/null 2>&1; then
    python -m json.tool < "$1" >/dev/null 2>&1 && return 0 || return 1
  fi
  return 2
}

toml_valid() {
  if command -v python >/dev/null 2>&1; then
    python -c "import tomllib,sys; tomllib.load(sys.stdin.buffer)" < "$1" >/dev/null 2>&1 && return 0 || return 1
  fi
  return 2
}

check_config() {
  # $1 = Datei relativ zum Root, $2 = json|toml|plain
  local rel="$1" kind="$2" file="$ROOT/$1"
  if [ ! -f "$file" ]; then
    fail "Code-Config $rel" "Datei fehlt"
    return
  fi
  case "$kind" in
    json) json_valid "$file"; rc=$? ;;
    toml) toml_valid "$file"; rc=$? ;;
    *) rc=0 ;;
  esac
  case "$rc" in
    0) pass "Code-Config $rel (vorhanden + valide)" ;;
    1) fail "Code-Config $rel" "syntaktisch NICHT valide" ;;
    2) skip "Code-Config $rel Validierung" "kein node/python verfuegbar, Existenz ok" ;;
  esac
}

case "$PROFILE" in
  python)  check_config "pyproject.toml" toml ;;
  node|node-ts) check_config "package.json" json ;;
  rust)    check_config "Cargo.toml" toml ;;
  go)      check_config "go.mod" plain ;;
  hybrid)
    FOUND=0
    while IFS= read -r f; do
      FOUND=1
      case "$f" in
        *.json) rel="${f#$ROOT/}"; check_config "$rel" json ;;
        *.toml) rel="${f#$ROOT/}"; check_config "$rel" toml ;;
        *)      rel="${f#$ROOT/}"; check_config "$rel" plain ;;
      esac
    done < <(find "$ROOT" -maxdepth 2 \( -name "pyproject.toml" -o -name "package.json" -o -name "Cargo.toml" -o -name "go.mod" \) -not -path "*/node_modules/*" 2>/dev/null)
    [ "$FOUND" -eq 0 ] && fail "Code-Configs (hybrid)" "keine Sprach-Config in Ebene 1-2 gefunden"
    ;;
  none|"") skip "Code-Gates" "kein Code-Profil uebergeben (none) — Configs ungeprueft" ;;
  *) skip "Code-Profil '$PROFILE'" "unbekanntes Profil, keine Config-Pruefung" ;;
esac

# .env.example-Gate: nur bei aktivem Code-Profil
if [ "$PROFILE" != "none" ] && [ -n "$PROFILE" ]; then
  if [ -f "$ROOT/.gitignore" ] && grep -qE '^\.env$|^\.env[^.]' "$ROOT/.gitignore"; then
    if [ -f "$ROOT/.env.example" ] || find "$ROOT" -maxdepth 2 -name ".env.example" -not -path "*/node_modules/*" 2>/dev/null | grep -q .; then
      pass ".env.example vorhanden (.env ist ignoriert)"
    else
      fail ".env.example" ".env steht in .gitignore, aber .env.example fehlt"
    fi
  fi
fi

# --- Gate 8: Text gegen Platte (nur WARN) --------------------------------
# WARUM (16.12.2026, Befund Master-Coach, Methode: ICM "status lives on disk"):
#   Eine handgepflegte Liste veraltet still. Im Befundprojekt nannte
#   coaching/CLAUDE.md eine von zwei Dateien; die zweite (gelerntes.md) war fuer
#   jeden unsichtbar, der dem Inhaltsverzeichnis traute. Kein Gate sah es.
#
# WAS: (a) Jede .md-Datei direkt in einem Bereich steht in dessen CLAUDE.md.
#      (b) Jeder Pfad in Backticks in den Instruktionsdateien liegt auf der Platte.
#
# WARN, NIE FAIL: Dieses Skript laeuft in bestehenden Projekten als Stop-Hook.
#   Ein neues Gate darf dort keine Sitzung blockieren. Und: ein Pfad kann
#   absichtlich auf etwas zeigen, das erst entsteht.
#
# BEWUSST UEBERSPRUNGEN (sonst bleibt das Gate dauerhaft gelb und wird ueberblaettert):
#   - Muster statt Pfade: <...>, *, {...}, JJJJ/YYYY/NNN, alles mit Leerzeichen
#   - Absolutes und Fremdes: /befehl, ~/..., C:/..., URLs
#   - Dateien, deren Name mit einer Ziffer beginnt (datierte/nummerierte Serien)
#   - Bereiche, deren CLAUDE.md `*.md` nennt (erklaeren sich selbst als Serie)
#   - was git ignoriert (darf fehlen: node_modules/, dist/, private Ordner)
#   - eingezaeunte Code-Bloecke
TGP_MISS=""
TGP_PATHS=0
TGP_LISTEN=0

tgp_pfade() {
  # $1 = Instruktionsdatei (voller Pfad)
  local file="$1" dir tok
  [ -f "$file" ] || return 0
  dir=$(dirname "$file")
  while IFS= read -r tok; do
    tok="${tok%%#*}"
    case "$tok" in
      ''|*[[:space:]]*|*'<'*|*'>'*|*'*'*|*'{'*|*'}'*|*'$'*|*'|'*|*'='*|*'('*|*')'*|*':'*|*'\'*|*'...'*|*'…'*) continue ;;
      /*|'~'*|-*|@*) continue ;;
      *JJJJ*|*YYYY*|*NNN*|*XXX*) continue ;;
    esac
    # Nur was wie Ordner oder Datei aussieht: endet auf "/", auf ".md", oder hat
    # Schraegstrich UND Dateiendung. "j/n" oder "PASS/FAIL" sind keine Pfade.
    case "$tok" in
      */|*.md) ;;
      */*) [[ "$tok" =~ \.[A-Za-z0-9]{1,5}$ ]] || continue ;;
      *) continue ;;
    esac
    TGP_PATHS=$((TGP_PATHS+1))
    [ -e "$ROOT/$tok" ] && continue
    [ -e "$dir/$tok" ] && continue
    git -C "$ROOT" check-ignore -q -- "$tok" 2>/dev/null && continue
    TGP_MISS="$TGP_MISS
      ${file#"$ROOT"/} nennt $tok — liegt nicht auf der Platte"
  done < <(sed '/^[[:space:]]*```/,/^[[:space:]]*```/d' "$file" 2>/dev/null \
           | grep -o '`[^`]*`' | tr -d '`' | sort -u)
  return 0
}

tgp_liste() {
  # $1 = Bereichs-CLAUDE.md (voller Pfad)
  local file="$1" dir base f
  dir=$(dirname "$file")
  grep -qF '*.md' "$file" 2>/dev/null && return 0
  TGP_LISTEN=$((TGP_LISTEN+1))
  for f in "$dir"/*.md; do
    [ -f "$f" ] || continue
    base=$(basename "$f")
    case "$base" in
      CLAUDE.md|AGENTS.md|README.md|_index.md|[0-9]*) continue ;;
    esac
    grep -qF -- "$base" "$file" && continue
    TGP_MISS="$TGP_MISS
      ${f#"$ROOT"/} fehlt in ${file#"$ROOT"/}"
  done
  return 0
}

for f in "$INSTR" CONTEXT.md REFERENCES.md; do
  tgp_pfade "$ROOT/$f"
done
while IFS= read -r f; do
  tgp_pfade "$f"
  tgp_liste "$f"
done < <(find "$ROOT" -mindepth 2 -name "CLAUDE.md" \
  -not -path "*/node_modules/*" -not -path "*/.git/*" \
  -not -path "*/target/*" -not -path "*/.venv/*" 2>/dev/null)

if [ -z "$TGP_MISS" ]; then
  pass "Text gegen Platte ($TGP_PATHS Pfade, $TGP_LISTEN Bereichs-Listen geprueft)"
else
  warn "Text gegen Platte" "Text und Platte weichen ab:$TGP_MISS"
fi

# --- Summary --------------------------------------------------------------
echo "----------------------------------------"
echo "ERGEBNIS: $PASSES PASS / $FAILS FAIL / $WARNS WARN / $SKIPS SKIP"
if [ "$FAILS" -gt 0 ]; then
  echo "GATES NICHT BESTANDEN — Phase 4.5 nicht starten."
  exit 1
fi
if [ "$WARNS" -gt 0 ]; then
  echo "Alle mechanischen Gates bestanden - $WARNS Warnung(en), kein Stopper."
else
  echo "Alle mechanischen Gates bestanden."
fi
exit 0
