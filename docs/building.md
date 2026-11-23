# Building and running Shadowrun: Dragonfall - Director's Cut

## Step by step

The same steps by hand. Prerequisites: Python 3.10+, .NET 8 SDK, Visual Studio 2022 with
"Desktop development with C++", LLVM 18+ (`C:\Program Files\LLVM`), Git.

1. Get netrecomp next to this repo:
   ```
   git clone -b sr-dfhk https://github.com/sp00nznet/netrecomp ..\netrecomp
   ```
2. Copy the game somewhere writable, e.g. `game\steam-2.0.9\`, and put `steam_appid.txt`
   (the game's Steam app id, from `tools/versions.json`) beside `Dragonfall.exe`.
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

- Every run sets `NR_NO_STEAM=1` (the Steam API reports not running, so nothing reaches
  Steam Cloud) and `NR_DATA_DIR=work\userdata` (saves and per-user folders stay in the
  repo). netrecomp's network policy allows loopback only unless `NR_NET_ALLOW` says more.
- `-force-d3d11`: D3D9 can't create a device on a desktop that isn't shown, and Unity's
  OpenGL fallback renders black there.
- `--pref`: Dragonfall keeps its own fullscreen setting in PlayerPrefs and defaults to
  fullscreen at the desktop resolution, which a hidden desktop can't do. The values are set
  for the run and put back afterwards.
- Append commands to `work\run_input.txt` while it runs. `tools\newgame-input.txt` is the
  command list that goes from the main menu through character creation into the first scene
  at 1280x720. `tools/smoke.sh` plays it load-tolerantly: it starts once the log shows the main menu,
  feeds one command at a time with every wait scaled (2.5x on a busy machine), and has the
  game screenshot itself once the first map loads:
  `bash tools/smoke.sh "$PWD" "Harebrained Schemes\Dragonfall" game/steam-2.0.9/Dragonfall.exe steam-2.0.9/Dragonfall_Data run 600 2.5`

## Building from source

`tools/setup.py` is the build: it drives netrecomp's translator and `build.py`
(clang-cl, x86). `tools/versions.json` maps `Assembly-CSharp.dll` hashes to versions, and the
built `mono.dll` checks the hash of each assembly Unity loads against the one it was compiled
from. See [docs/versions.md](docs/versions.md).

## Runtime notes

It needed no runtime work beyond what Returns needed: the same `mono.dll` code runs it.

The one method that doesn't lift is `WinFuncs.GetTouchPoint`, a P/Invoke for Windows touch
input that takes a struct with a `bool` by value (the same one as in Returns).

Known gaps (the game carries on past each): sockets have no internal calls yet (a `UdpClient`
throws `MissingMethodException` for `Socket_internal`), and Steamworks rejects two cloud
callback structs because `Marshal.SizeOf` ignores `[MarshalAs]` layouts.

