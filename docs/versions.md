# Versions

| File | Steam 2.0.9 |
|---|---|
| Player (`Dragonfall.exe`) | Unity 4.3.4f1 |
| `Assembly-CSharp.dll` | `4557573a...` |
| `Assembly-CSharp-firstpass.dll` | `ab5a0500...` |
| `Assembly-UnityScript.dll` | `16d82b18...` |
| `UnityEngine.dll` | `f2bb33a0...` |
| `Mono/mono.dll` (the one replaced) | `88006b3e...` |

(full hash of `Assembly-CSharp.dll` in `tools/versions.json`). Setup picks the version from
that hash, and the built `mono.dll` checks each assembly Unity loads against the one it was
compiled from.

The Steam copy keeps Steam integration (`SteamworksManaged.dll` P/Invokes into
`SteamworksNative.dll`); a copy outside the Steam folder starts with `steam_appid.txt`
(300550) beside the exe while the Steam client runs. Setup leaves out the `Soundtrack`
folder, which the game doesn't read.

The player asks `mono.dll` for the same 181 exports as Shadowrun Returns' Unity 4.2 player.

A GOG release exists; its hashes aren't in `versions.json` yet.
