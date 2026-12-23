# Project Status

- **Project:** Lemonade Tycoon 0.1.0 (working title)
- **Engine:** Godot 4.7.2 stable, Compatibility renderer
- **Phase:** Playable prototype, approved by the user on 2026-12-23
- **Current branch:** `develop`; no branch is waiting for approval

| System | Status |
|---|---|
| Simulation, upgrades, weather, prices, medals | Tested |
| Saving, continuing, record | Tested |
| Menus, HUD, settings, English and German | Tested |
| Street scene and stand | Implemented, checked in screenshots |
| Sound effects | Implemented, not checked by ear |
| Music, Windows export | Not included |

## Test results (2026-12-23, Windows 11)

| Check | Command | Result |
|---|---|---|
| Automated tests | `sh tests/run_all.sh` | Passed: 25 of 25 |
| Balance | `sh tools/simulate_balance.sh` | Watcher about $4k, casual $7k to $11k, active $450k to $830k |
| Screenshots 1280x720, 1920x1080, 2560x1080 | `sh tools/capture_all.sh <directory>` | Passed |
| Frame time at 1920x1080, full stand in rain, debug build, Radeon RX 7900 XT | `tools/measure_frame_time.gd` | 3.9 ms average, 5.1 ms 99th percentile |
| Complete run by a human, game feel, sound | | Not run |
| Gamepad hardware | | Could not run: no device |

## Known limitations

- "Lemonade Tycoon" is the name of an existing commercial game; rename before publishing.
- No time passes while the game is closed.

## Next step

To be decided with the user, for example a Windows export or music.
