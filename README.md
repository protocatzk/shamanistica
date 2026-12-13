# Shamanistica

WoW-Addon fuer **WoW: Forever** (Client 1.60.1, `## Interface: 16001`, Vanilla-Content) – Prioritaets-Helfer fuer **Verstaerker-Schamanen** (Enhancement, Vanilla).

## Funktion

Ein bewegliches Fenster im Stock-Look zeigt den naechsten empfohlenen Zauber mit Icon und Grund an:

- **Searing Totem** oben halten bzw. rechtzeitig erneuern (Restzeit steht unten im Fenster)
- **Flammenschock** aufziehen / erneuern, sobald weniger als 4,5s verbleiben
- **Erdschock**, sobald die Abklingzeit bereit ist
- Außerhalb des Kampfes: fehlende **Waffenbuffs** (Windzorn / Flammenzunge) und **Blitzschlag-Schild**
- Unten graue Statuszeile mit der verbleibenden Feuertotem-Zeit

## Installation

1. Den Ordner `Shamanistica` nach `World of Warcraft\_forever_\Interface\AddOns\` kopieren (der `.toc` muss direkt im AddOn-Ordner liegen).
2. Spiel komplett neu starten (nicht nur `/reload`).

## Bedienung

| Befehl | Wirkung |
|---|---|
| `/sham` | Fenster fixieren / verschiebbar umschalten |
| `/sham unlock` / `/sham lock` | Fenster verschieben / fixieren |
| `/sham reset` | Position zuruecksetzen |
| `/sham scale 0.5-2.5` | Groesse aendern |
| `/sham hide` / `/sham show` | Fenster aus-/einblenden |

Das Fenster wird nur angezeigt, wenn der Charakter Schamane mit Verstaerker-Skillung ist.

## UI

Stock-Look des Clients: Tooltip-Rahmen (`UI-Tooltip-Border`), Aktionsbutton-Slot mit Cooldown-Sweep auf dem empfohlenen Zauber, native Fontfarben (Gold/Weiss/Grau), Hover-Highlight beim Verschieben.
