# Shamanistica

WoW-Addon fuer **WoW Forever** (3.3.5a Client, `Interface: 30300`) – Prioritaets-Helfer fuer **Verstaerker-Schamanen** (Enhancement).

## Funktion

Ein bewegliches Fenster zeigt den naechsten empfohlenen Zauber mit Icon und Grund an:

- **Feuertotem (Searing Totem)** oben halten bzw. rechtzeitig erneuern
- **Stormstrike** sobald die Abklingzeit bereit ist
- **Flammenschock** aufziehen / erneuern, sobald weniger als 6s verbleiben
- **Lava Lash**, wenn Flammenschock auf dem Ziel aktiv ist
- **Blitzschlag** bei vollen **Maelstrom-Stapeln (5)**
- **Erdschock** als Fueller
- Außerhalb des Kampfes: fehlende **Waffenbuffs** (Windzorn / Flammenzunge) und **Blitzschlag-Schild**
- Darunter eine Zeile mit den Rest-Abklingzeiten von Geisterwoelfen, Elementarer Meisterschaft und Schamanistischer Wut
- Stock-Look des 3.3.5-Interface: Tooltip-Rahmen, Aktionsbutton-Slot mit Cooldown-Sweep, Gold-/Grau-Textfarben, Hover-Highlight beim Verschieben

## Installation

**Variante A – Release-ZIP:** Die neueste `Shamanistica-vX.Y.Z.zip` von der [Releases-Seite](../../releases) herunterladen und den enthaltenen Ordner `Shamanistica` nach `World of Warcraft\Interface\AddOns\` entpacken.

**Variante B – Manuell:** Den Ordner `Shamanistica` nach `World of Warcraft\Interface\AddOns\` kopieren.

Danach im Spiel `/reload` ausfuehren.

## Bedienung

| Befehl | Wirkung |
|---|---|
| `/sham` | Fenster fixieren / verschiebbar umschalten |
| `/sham unlock` / `/sham lock` | Fenster verschieben / fixieren |
| `/sham reset` | Position zuruecksetzen |
| `/sham scale 0.5-2.5` | Groesse aendern |
| `/sham hide` / `/sham show` | Fenster aus-/einblenden |

Das Fenster wird nur angezeigt, wenn der Charakter Schamane mit Verstaerker-Talenten ist.

## Entwicklung

Konventionen fuer Issues, Commits, Versionierung und Releases: [CONTRIBUTING.md](CONTRIBUTING.md). Releases entstehen automatisch per Tag `vX.Y.Z` – siehe [Release-Workflow](.github/workflows/release.yml).
