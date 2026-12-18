Aktiviere den Skill `spark` (liegt unter `~/.claude/skills/spark/SKILL.md`)
und fuehre den Bootstrap-Prozess gemaess TIEFEN-PRINZIP durch.

**Flags zuerst aus dem Text ziehen** (bevor die Eingangs-Erkennung laeuft):

- `--skip-anchor` → an Phase 1.6 durchreichen: Schleifstein-Fragen entfallen,
  CONTEXT.md bekommt den TODO-Marker. Flag aus dem Text entfernen, Rest
  normal verarbeiten.

Wenn der User nach dem Befehl noch Text mitgibt — egal ob kurzer Hinweis
(`/spark mein-projekt`) oder ausfuehrliche Beschreibung (`/spark <mehrere Saetze>`)
— behandle den Rest-Text als Eingang fuer Phase 0.1 (Eingangs-Erkennung):

- Sieht der Text aus wie ein Projekt-Name (kebab-case, einzelne Woerter)? →
  als Vorschlag fuer den Projekt-Namen behandeln, restliche Phasen normal
- Enthaelt der Text "bestehend" / "existing" / "migration" / "vorhandenes" /
  "bestehender Ordner"? → Phase 0 direkt auf Migrations-Modus stellen.
  Steht ein Pfad im Text (absolut oder `~/...`)? → als Pfad des bestehenden
  Ordners uebernehmen, nicht nochmal danach fragen
- Enthaelt der Text "neu" / "new" / "fresh" / "neues Projekt"? → Phase 0
  direkt auf Neu-Modus stellen
- Ist der Text ≥200 Zeichen UND enthaelt Tools/Audience/Aktivitaet? → als
  Reichhaltige Beschreibung behandeln, direkt zu Phase 1 (nur die
  Schleifstein-Fragen aus 1.6 laufen noch, keine Basis-Fragen)
- Sonst → Phase 0 normal starten (kombinierter Frage-Block aus 0.2)

Der Skill-Inhalt (SKILL.md) ist die verbindliche Quelle — folge dem Workflow
dort. Dieser Command ist nur Trigger + Vor-Ausfuellung.
