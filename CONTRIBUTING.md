# Konventionen: Issues, Dokumentation & Versionierung

## Issues

- Vor dem Anlegen: bestehende Issues suchen (offen **und** geschlossen).
- Beim Anlegen das passende Template nutzen:
  - **Bug report** – mit Reproduktionsschritten und der Addon-Version aus `Shamanistica/Shamanistica.toc` (`## Version`).
  - **Feature request** – zuerst das Problem beschreiben, dann die Loesung.
- Ein Issue = ein Thema. Neue Symptome oder Wuensche → eigenes Issue.
- Titel praezise und im Imperativ: „Flammenschock-Erneuerung zu frueh empfohlen", nicht „Priorität falsch".

### Labels

| Label | Bedeutung |
|---|---|
| `bug` | Fehlverhalten im Addon |
| `enhancement` | Verbesserung / neue Funktion |
| `priority` | Kernlogik der Zauber-Prioritaet betreffend |
| `ui` | Darstellung, Fenster, Styling |
| `docs` | README, Konventionen, Dokumentation |
| `released` | Fix ist in einem Release gelandet (schliessen erst nach Release) |

Issues werden erst mit `released` geschlossen, wenn der Fix in einem getaggten Release verfuegbar ist.

## Commits

Conventional-Commits-Format (wie bisher im Repo):

```
feat(ui): tooltip frame styling
fix(priority): recommend Lava Lash only with Flame Shock active
docs: describe release process
chore: update version
```

Typen: `feat`, `fix`, `docs`, `chore`. Scope optional (`priority`, `ui`, `packaging`).

## Versionierung (SemVer)

Version `X.Y.Z` in `Shamanistica/Shamanistica.toc` (`## Version`) ist die einzige Quelle der Wahrheit.

- **X (major)**: inkompatible Aenderungen (SavedVariables-Format bricht, Befehle entfernen)
- **Y (minor)**: neue Funktionen (`feat`)
- **Z (patch)**: Bugfixes (`fix`)

## Release-Prozess

1. `## Version` in `Shamanistica/Shamanistica.toc` erhoehen.
2. README anpassen, falls sich Bedienung oder Funktion geaendert hat.
3. Commit + Push auf `stream`.
4. Tag setzen und pushen: `git tag v1.0.1 && git push origin v1.0.1` – **Tag muss exakt der .toc-Version entsprechen** (`vX.Y.Z`).
5. Der [Release-Workflow](.github/workflows/release.yml) prueft Tag gegen .toc-Version, packt `dist/Shamanistica-vX.Y.Z.zip` und erstellt einen **Draft-Release** mit dem ZIP als Asset.
6. Draft-Release im GitHub-UI pruefen (Notes ggf. ergaenzen) und veroeffentlichen. Referenzierte Issues mit `released` schliessen.

Die ZIP enthaelt den Ordner `Shamanistica/` und kann direkt nach `World of Warcraft\Interface\AddOns\` entpackt werden.

## Dokumentation

- `README.md`: alles, was Nutzer kennen muessen – Funktion, Installation, Befehle. Bei jedem `feat`/`fix` mit nutz­sichtbarer Aenderung aktualisieren.
- Code-Konventionen: Lua im Stil der bestehenden Datei (2 Spaces, `local`, camelCase, keine globalen Variablen außer dem Addon-Frame).
