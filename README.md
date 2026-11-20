# Shadowrun: Dragonfall - Director's Cut: static recompilation

Shadowrun: Dragonfall - Director's Cut (Harebrained Schemes, 2014) recompiled with
[netrecomp](https://github.com/sp00nznet/netrecomp): all of the game's C# (and the
Unity engine's managed side and the class library) is compiled ahead of time to native
code, and Unity's player runs it through a drop-in `mono.dll` instead of mono's JIT.
The **Steam** release (2.0.9, Unity 4.3.4f1) is supported.

This repo carries the setup and the per-title notes; the compiler and runtime live in
netrecomp, which follows the house style of [pcrecomp](https://github.com/sp00nznet/pcrecomp).
It is the second title after [Shadowrun Returns](https://github.com/sp00nznet/shadowrun-returns-recomp)
and is laid out the same way.

**Generated source is not distributed, and neither is any game data.** You supply your own
copy of the game; the recompiler runs on your machine and writes into gitignored folders.

## Status

**v0.1.0-dev, pre-alpha. In game: New Game through character creation into the first scene.**

| Step | Steam 2.0.9 |
|---|---|
| Version detection (Assembly-CSharp.dll SHA-256) | yes |
| Managed code lifted to C | 98416/98417 methods (4788 icalls, 450/451 P/Invokes) |
| Generated C compiles | yes (69 files, ~146 MB) |
| `mono.dll` links and Unity's player loads it | yes (the 4.3 player asks for the same 181 exports as Returns' 4.2) |
| Main menu, windowed | yes (screenshot below) |
| In game | yes: campaign select, difficulty, character creation (gender, race, archetype, karma, etiquette, typed name), the Harfeld Manor briefing loads and autosaves, the first scene plays and its opening dialogue advances. Combat not reached yet |

It needed no runtime work beyond what Returns needed: the same `mono.dll` code runs it.

The one method that doesn't lift is `WinFuncs.GetTouchPoint`, a P/Invoke for Windows touch
input that takes a struct with a `bool` by value (the same one as in Returns).

Known gaps (the game carries on past each): sockets have no internal calls yet (a `UdpClient`
throws `MissingMethodException` for `Socket_internal`), and Steamworks rejects two cloud
callback structs because `Marshal.SizeOf` ignores `[MarshalAs]` layouts.

## Screenshots

Steam 2.0.9, 1280x720 windowed, recompiled `mono.dll`. Taken by the game itself
(`NR_INPUT` `shot`) on a hidden desktop.

![Main menu](docs/screenshots/main-menu-steam.png)

New Game, character creation:

![Character creation](docs/screenshots/new-game-steam.png)

The first scene, Harfeld Manor:

![First scene](docs/screenshots/first-scene-steam.png)

![Opening dialogue](docs/screenshots/dialogue-steam.png)

## Getting Started

You need your own copy of Shadowrun: Dragonfall - Director's Cut from Steam.

### Quick start

1. Download this repo (Code > Download ZIP) and unzip it anywhere.
2. Double-click **`Setup.cmd`**. It checks for Python, the .NET 8 SDK, the Visual Studio
   C++ build tools, LLVM and Git, and asks before installing any of them (with sizes). It
   then finds the game in your Steam library, copies it into `game\<version>\`, recompiles
   it and installs the result into that copy. Your own install is never changed.
3. Run **`Play Shadowrun Dragonfall (steam-2.0.9).cmd`**. The Steam client needs to be running.

A failed run stops with one sentence saying what to do, and writes details to `setup.log`.
Running it again skips what's done.

### Step by step

The same steps by hand. Prerequisites: Python 3.10+, .NET 8 SDK, Visual Studio 2022 with
"Desktop development with C++", LLVM 18+ (`C:\Program Files\LLVM`), Git.

1. Get netrecomp next to this repo:
   ```
   git clone https://github.com/sp00nznet/netrecomp ..\netrecomp
   ```
2. Copy the game somewhere writable, e.g. `game\steam-2.0.9\`, and put `steam_appid.txt`
   (`300550`) beside `Dragonfall.exe`.
3. Recompile the managed code:
   ```
   dotnet build -c Release ..\netrecomp\tools\netrecomp
   dotnet ..\netrecomp\tools\netrecomp\bin\Release\net8.0\netrecomp.dll lift game\steam-2.0.9\Dragonfall_Data\Managed -o work\steam-2.0.9\gen
   ```
   Expected: `lifted 98416/98417 methods (4788 icalls, 450/451 pinvokes) in 12s -> work\steam-2.0.9\gen`
4. Compile `mono.dll` (10-20 minutes on a desktop; it is ~146 MB of C):
   ```
   py -3 ..\netrecomp\tools\build.py --gen work\steam-2.0.9\gen --out work\steam-2.0.9\mono.dll
   ```
5. Replace `game\steam-2.0.9\Dragonfall_Data\Mono\mono.dll` with it (keep the original).

Usual trip-ups: `python` opening the Microsoft Store means the Store alias is on, so use
`py`. A new PATH needs a new terminal window. In Git Bash, pass `--opt=-O1`, not `/O1`.

## Usage

```
Dragonfall.exe                                  normal run (from game\<version>\)
set NR_DEBUG=1                                  print every managed throw and fault with a native stack
set NR_INPUT=input.txt                          play from a command file (click X Y, key VK, wait MS, shot PATH)
set NR_MUTE=1                                   mute the game's own audio
```

### Test runs on a hidden desktop

`tools\hiddenrun.py` runs the copy on a private desktop (nothing appears on your screens and
focus is never taken), muted, with scripted input, and has the game save screenshots itself:

```
py -3 tools\hiddenrun.py --prefs "Harebrained Schemes\Dragonfall" --pref Settings.IsFullScreen=0 --pref Settings.ResolutionFullScreen=0 --secs 300 --shot 60 --out work\run -- game\steam-2.0.9\Dragonfall.exe -force-d3d11
```

- `-force-d3d11`: D3D9 can't create a device on a desktop that isn't shown, and Unity's
  OpenGL fallback renders black there.
- `--pref`: Dragonfall keeps its own fullscreen setting in PlayerPrefs and defaults to
  fullscreen at the desktop resolution, which a hidden desktop can't do. The values are set
  for the run and put back afterwards.
- Append commands to `work\run_input.txt` while it runs. `tools\newgame-input.txt` is the
  command list that goes from the main menu through character creation into the first scene
  at 1280x720.

## Building from source

`tools/setup.py` is the build: it drives netrecomp's translator and `build.py`
(clang-cl, x86). `tools/versions.json` maps `Assembly-CSharp.dll` hashes to versions, and the
built `mono.dll` checks the hash of each assembly Unity loads against the one it was compiled
from. See [docs/versions.md](docs/versions.md).

## License

MIT, see [LICENSE](LICENSE). Shadowrun: Dragonfall is (c) Harebrained Holdings; nothing from
it is in this repo.
