# Lemonade Tycoon

A small idle/clicker game: one lemonade stand, 30 days, as much profit as possible. English and German. A run takes about 10 minutes.

## Start

Requires Godot 4.7.2. The executables are not part of the repository; place them in this folder and run:

```powershell
.\Godot_v4.7.2-stable_win64.exe --path .
```

On a fresh checkout, import once first:

```powershell
.\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import
```

## Controls

| Action | Mouse | Keyboard | Gamepad |
|---|---|---|---|
| Sell lemonade (hold to repeat) | Click the stand or the button | S | X / Square |
| Move focus, confirm | Click | Arrow keys, Enter or Space | D-pad, A / Cross |
| Pause, back | Menu button | Esc | B / Circle |
| Debug tools (debug builds only) | | F12 | |

## Development

- `sh tests/run_all.sh`: automated tests
- `sh tools/simulate_balance.sh`: plays full runs with four play styles
- `sh tools/capture_all.sh <directory>`: screenshots in several languages and sizes
- `tools/create_sounds.gd`: regenerates the sound effects

Balance values are in `scripts/core/stand_balance.gd`, texts in `assets/localization/translations.csv`.
