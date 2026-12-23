# Game Design Document: Lemonade Tycoon

Stand: 2026-12-23. „Lemonade Tycoon“ ist ein Arbeitstitel. Es gibt bereits ein kommerzielles Spiel dieses Namens; vor einer Veröffentlichung braucht das Projekt einen eigenen Namen.

## Entscheidungen des Nutzers

| Frage | Antwort |
|---|---|
| Spielablauf | Idle/Clicker |
| Darstellung | 2D-Cartoon |
| Umfang | Kleiner Klassiker: ein Stand, 30 Tage, möglichst viel Gewinn |
| Sprachen | Deutsch und Englisch, im Spiel umschaltbar |

Annahmen, die der Nutzer nicht ausdrücklich bestätigt hat: Einzelspieler, Windows-Desktop, Bedienung mit Maus, Tastatur oder Gamepad.

## Überblick

Der Spieler führt einen einzigen Limonadenstand. Er presst Limonade per Klick, kauft Helfer und Maschinen, die von selbst verkaufen, und reagiert auf das Wetter. Eine Partie dauert 30 Spieltage zu je 20 Sekunden, also etwa 10 Minuten.

**Design-Säulen**

1. Jeder Klick und jeder Kauf wirkt sofort.
2. Der Stand wächst sichtbar mit.
3. Das feste Ende macht jede Investition zur Entscheidung: Lohnt sie sich noch?

## Ziel und Wertung

Gewertet wird das **Bargeld am Ende von Tag 30**. Wer zu spät investiert, verliert Gewinn. Es gibt keine Niederlage, sondern Medaillen und einen gespeicherten Rekord.

## Gameplay-Schleife

Klicken → Geld → Ausbau → mehr Einnahmen pro Sekunde → Wetter und Preis abstimmen → Tagesende → nächster Tag.

## Mechaniken

- **Klicken:** Ein Klick auf den Stand verkauft Limonade. Gedrückt halten wiederholt die Aktion, schnelles Tippen ist nie Pflicht.
- **Produktion** (`Helper`, `Juicer`, `Cooler`, `Dispenser`, `Lemon Robot`): verkauft automatisch und ist unbegrenzt kaufbar. Der Preis steigt mit jedem Kauf.
- **Verbesserungen** (`Quick Hands`, `Secret Recipe`, `Advertising`, `Parasol`): begrenzte Stufen für Klickstärke, Becherpreis, Nachfrage und Wetterschutz.
- **Wetter** (`Rain`, `Cloudy`, `Sunny`, `Heatwave`): bestimmt die Nachfrage. Das Wetter von morgen wird angezeigt.
- **Becherpreis** (`Low`, `Normal`, `High`): Bei Regen lohnt sich der niedrige, bei Hitze der hohe, sonst der normale Preis.

Medaillen: Bronze ab 5.000 $, Silber ab 50.000 $, Gold ab 400.000 $. In der Simulation erreicht reines Zuschauen etwa 4.000 $, lockeres Spielen 7.000–10.000 $ und aktives, planvolles Spielen 450.000–830.000 $.

Alle Zahlen stehen in `scripts/core/stand_balance.gd`. `tools/simulate_balance.gd` spielt die Partie mit verschiedenen Spielweisen durch.

## Oberfläche

Hauptmenü (Fortsetzen, Neues Spiel, Einstellungen, Mitwirkende, Beenden), HUD, Pause, Endabrechnung. Einstellungen: Sprache, Lautstärke, Textgröße bis 150 %, Vollbild, weniger Bewegung.

## Speichern

Automatisch alle 10 Sekunden, am Tagesende und beim Verlassen. Bei geschlossenem Spiel vergeht keine Zeit und es gibt keine Offline-Einnahmen, weil die Partie auf 30 Tage begrenzt ist.

## Grafik und Audio

Flache Cartoon-Formen mit dunkelbrauner Kontur, vollständig in Godot gezeichnet. Soundeffekte erzeugt `tools/create_sounds.gd`. Musik ist nicht enthalten.

## Architektur

| Ebene | Ort |
|---|---|
| Regeln und Zustand | `scripts/core/stand_simulation.gd` |
| Zahlen | `scripts/core/stand_balance.gd` |
| Ablauf | `scripts/core/game.gd` |
| Spielwelt | `scripts/world/` |
| Oberfläche | `ui/` |
| Persistenz | `scripts/save/` |

Leistungsziel: 60 FPS bei 1920×1080.

## Abnahmekriterien

- Eine Partie lässt sich von Tag 1 bis zur Endabrechnung spielen.
- Aktives Spielen bringt deutlich mehr als Zuschauen; jede Medaille ist erreichbar.
- Speichern, Neustart und Fortsetzen stellen denselben Stand her.
- Alle Texte erscheinen auf Deutsch und Englisch ohne sichtbare Schlüssel.
