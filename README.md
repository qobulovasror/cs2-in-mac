# cs2-in-mac

Run the Windows version of **Counter-Strike 2** on Apple Silicon Macs. A small launcher (one bash script and a SwiftUI app) on top of Wine, DXMT and DXVK.

**English** · [O'zbekcha](README.uz.md)

> [!WARNING]
> **Unofficial project.** Not affiliated with or endorsed by Valve or Apple. Valve does not support CS2 on macOS. You run it through Wine at your own risk. Read [Warnings](#warnings) before playing on an account you care about.

<p align="center"><img src="docs/images/app.png" width="460" alt="CS2InMac app window"></p>

## Why

CS2 has no macOS build: in 2023 Valve released it for Windows and Linux only. This project runs the Windows build through a compatibility layer, the same idea as CrossOver or Whisky, reduced to one script and one window. Every download is pinned and every setting is visible in the script.

## Requirements

- Apple Silicon Mac (M1 or newer)
- macOS 15 or newer (only macOS 27 has been tested, see [Warnings](#warnings))
- Rosetta 2: `softwareupdate --install-rosetta --agree-to-license`
- About 70 GB of free disk space (CS2 alone is ~60 GB)
- Xcode Command Line Tools, only to build from source: `xcode-select --install`

## Download

1. Download `CS2InMac-<version>.zip` from [Releases](https://github.com/qobulovasror/cs2-in-mac/releases/latest), unzip it and move `CS2InMac.app` to Applications.
2. Open it. macOS will say it could not verify the app: it is ad-hoc signed, not notarized (that needs a paid Apple Developer ID). Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**. You need to do this only once.
3. Press **Sozlash** (Setup): it downloads the Wine engine and Steam. Then press **O'ynash** (Play): log in to Steam, install CS2 and press O'ynash again.

The app's labels are in Uzbek: **O'ynash** = Play, **Steam oynasi** = Steam window, **To'xtatish** = Stop, **Sozlash / Qayta sozlash** = Setup / Re-run setup, **Holat** = Status.

## Quick start (from source)

```bash
git clone https://github.com/qobulovasror/cs2-in-mac.git
cd cs2-in-mac
./cs2inmac setup   # Wine engine (~480 MB), Windows prefix, Steam
./cs2inmac play    # first run: log in to Steam and install CS2, then run play again
```

Or build the app and use buttons instead:

```bash
./app/build.sh
open app/build/CS2InMac.app
```

### Commands

| Command | What it does |
|---|---|
| `setup` | Downloads the Wine engine (SHA-256 checked), creates the Windows prefix, installs Steam and sets up graphics routing. Safe to run again. |
| `play [options]` | Starts CS2 through Steam with the Steam window hidden. If CS2 is not installed, opens Steam's install dialog. Extra options go to CS2. |
| `steam` | Opens the Steam window (settings, friends, updates). |
| `stop` | Stops Steam, CS2 and every Wine process of this prefix. |
| `status` | Shows what is installed. |

The app has the same actions as buttons. Buttons follow the current state, a double click cannot start the game twice, stopping during a game asks for confirmation, and quitting during setup asks first.

<p align="center"><img src="docs/images/ingame.jpg" width="720" alt="CS2 running on a MacBook Pro M1 Pro"></p>

## How it works

<p align="center"><img src="docs/images/architecture.svg" width="680" alt="Architecture: cs2.exe draws through DXMT, the Steam window through DXVK and MoltenVK, both to Metal"></p>

- **Rosetta 2** translates x86_64 code to ARM64.
- **Wine 11.19** implements the Windows API. The build comes from the [Whisky engine](https://github.com/frankea/Whisky) (v4.8.11), which is based on CrossOver's Wine sources.
- **cs2.exe** draws through **DXMT** (Direct3D 11 → Metal).
- **The Steam window** (`steamwebhelper.exe`, Chromium) can't draw on DXMT, so it uses **DXVK → MoltenVK → Metal**.
- The routing is per process: Wine `AppDefaults` DLL overrides, with DXMT's DLLs next to `cs2.exe` and DXVK's DLLs in `system32`.
- `ROSETTA_ADVERTISE_AVX=1` lets CS2 use its AVX code paths. In testing it raised FPS by about 15%.
- DXMT keeps a shader cache, so the stutter from the first smoke or molotov happens only once.

Everything lives in `~/Library/Application Support/cs2InMac`. Delete that folder to uninstall completely.

## Performance

MacBook Pro M1 Pro (8 CPU / 14 GPU cores, 16 GB RAM), 1512×982, all settings Low, practice with bots:

| Situation | FPS |
|---|---|
| Calm | 70–80 |
| Heavy fights (smokes, molotovs) | drops to about 30–40 (measured before the AVX change) |

GPU load was around 80% and there was no thermal throttling in a 1 h 45 min session. Translation overhead is the limit, so don't expect native-level performance.

## Warnings

- **No affiliation.** Counter-Strike, Steam and VAC are trademarks of Valve Corporation. Apple, Mac, Metal and Rosetta are trademarks of Apple Inc. This project is not connected to either company.
- **VAC.** The launcher does not touch CS2's own files or memory and does not use `-insecure`. It only adds DXMT's `d3d11.dll`, `dxgi.dll` and `d3d10core.dll` to `game/bin/win64`, because that is how Wine gives DXMT to `cs2.exe` only. Running unmodified CS2 through Wine is generally considered low risk, but Valve gives no guarantee. If your inventory is valuable, weigh that risk.
- **FACEIT** and other kernel-level anti-cheats do not work under Wine.
- **Tested on one machine only:** MacBook Pro M1 Pro, macOS 27. Other Macs and macOS versions are untested. Reports are welcome in Issues.
- **Rosetta 2's future.** Apple has announced that after macOS 27 Rosetta 2 will remain only for a limited set of older games. This project depends on it.
- **Your Steam login** happens inside the Wine prefix, the same way as on Windows. The launcher never sees your credentials. `setup` downloads only two files: the Wine engine from GitHub (SHA-256 pinned) and `SteamSetup.exe` from Valve's CDN.
- **No warranty.** See [LICENSE](LICENSE).

## Troubleshooting

| Problem | Fix |
|---|---|
| Steam stuck at "Update complete, launching Steam…" | `./cs2inmac stop`, then `./cs2inmac play` |
| Steam window froze after closing it with the red button | `./cs2inmac stop`. Close Steam with `stop` (or the app's Stop button) |
| Stutter on the first smoke or molotov | Shader compilation. It happens once and is cached afterwards |
| Something else | `./cs2inmac status`, logs in `~/Library/Application Support/cs2InMac/logs` |

## Project layout

```
cs2inmac            launcher script (bash)
app/CS2InMac.swift  SwiftUI app around the script
app/build.sh        builds app/build/CS2InMac.app and the release zip (no Xcode needed)
docs/research.md    background research before the project (Uzbek)
```

## Credits

- [Wine](https://www.winehq.org) and CodeWeavers' [CrossOver](https://www.codeweavers.com/crossover) sources
- [Whisky engine](https://github.com/frankea/Whisky) by frankea: the prebuilt Wine + DXMT + DXVK bundle
- [DXMT](https://github.com/3Shain/dxmt), [DXVK](https://github.com/doitsujin/dxvk), [MoltenVK](https://github.com/KhronosGroup/MoltenVK)
- Idea of per-process Direct3D routing: [Vaelos / rawr-silicon](https://github.com/0xzcr/rawr-silicon)
- Notes on `-no-cef-sandbox`, launching through Steam and VAC: [cs2-apple-silicon](https://github.com/piwas-21/cs2-apple-silicon) (ideas from its docs, no code copied)

## License

[MIT](LICENSE). It covers this repository's code only. Wine, DXMT, DXVK, MoltenVK and Steam keep their own licenses. They are not shipped here; `setup` downloads them from their official sources.
