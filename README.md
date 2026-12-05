# Shadowrun: Dragonfall - Director's Cut — Static Recompilation

Static recompilation of **Shadowrun: Dragonfall - Director's Cut** (Harebrained
Schemes, 2014), the Steam release 2.0.9 (Unity 4.3.4f1). All of the game's C#,
Unity's managed side and the class library are compiled ahead of time to C, and
Unity's player runs it through a drop-in `mono.dll` instead of mono's JIT: the
game's own code, recompiled, with nothing JIT-compiled at run time.

Built on [netrecomp](https://github.com/sp00nznet/netrecomp), branch `sr-dfhk`
(the same runtime as Shadowrun Returns), the .NET sibling of the
[pcrecomp](https://github.com/sp00nznet/pcrecomp) toolchain, and following the
house style the two share. pcrecomp's x86 lifter isn't used: a Unity game's own
code is IL, and the IL is what gets compiled. The other Unity games on
netrecomp are
[Shadowrun Returns](https://github.com/sp00nznet/shadowrun-returns-recomp),
[Hong Kong](https://github.com/sp00nznet/shadowrun-hongkong-recomp),
[Chronicles](https://github.com/sp00nznet/shadowrun-chronicles-recomp),
[Wasteland 2](https://github.com/sp00nznet/wasteland2-recomp),
[BATTLETECH](https://github.com/sp00nznet/battletech-recomp) and
[Despotism 3k](https://github.com/sp00nznet/despotism3k-recomp).

![First scene](docs/screenshots/first-scene-steam.png)

## Getting Started

You need **your own copy**: the Steam build of *Shadowrun: Dragonfall -
Director's Cut*. Nothing from the game is in this repository or downloaded for
you; everything is built on your machine from your copy, into gitignored
folders.

### The installer

Download the installer for your system from the
[latest release](https://github.com/sp00nznet/shadowrun-dragonfall-recomp/releases/latest) and run
it. It finds your copy (or asks for the folder), downloads this repository and
builds it with the setup script below, so the result is the same.

### The setup scripts

1. Download this repository (the green **Code** button, then **Download ZIP**)
   and unzip it anywhere.
2. Double-click **`Setup.cmd`**. It checks for Python, the .NET 8 SDK, the
   Visual Studio C++ build tools, LLVM and Git, and asks before installing any
   of them (with sizes). It then finds the game in your Steam library, copies
   it into `game\<version>\`, recompiles it and installs the result into that
   copy; your install is never changed.
3. Run **`Play Shadowrun Dragonfall (steam-2.0.9).cmd`** with the Steam client running.

A failed run stops with one sentence saying what to do, and writes details to
`setup.log`. Running it again skips what's done. The built `mono.dll` checks
each assembly Unity loads against the one it was compiled from
([docs/versions.md](docs/versions.md)).

### Building by hand

Building by hand, usage and hidden-desktop test runs are in
**[docs/building.md](docs/building.md)**.

## Status

**v0.1.0-dev, pre-alpha.** In game: campaign select, difficulty, character
creation, the Harfeld Manor briefing loads and autosaves, and the first scene
plays and its opening dialogue advances. Combat not reached yet.

| | Steam 2.0.9 |
|---|---|
| Methods lifted to C | 98,416 of 98,417 (4,788 icalls, 450 of 451 P/Invokes) |
| Generated C | compiles, 69 files, about 146 MB |
| How far it plays | New Game to the first scene's opening dialogue |
| Retest 2026-11-23 | netrecomp `sr-dfhk` 01c987e (Chronicles/BATTLETECH runtime fixes, fail-closed network policy, Steam API off): New Game to the first scene's opening dialogue again, autosave in `work/userdata` ([screenshot](docs/screenshots/retest-sr-dfhk.png)) |

It needed no runtime work beyond what Returns needed. Known gaps are in
[docs/building.md](docs/building.md#runtime-notes); [ROADMAP.md](ROADMAP.md) is what comes next.

## Screenshots

Steam 2.0.9, 1280x720 windowed, recompiled `mono.dll`, taken by the game itself
on a hidden desktop.

| | |
|---|---|
| ![Main menu](docs/screenshots/main-menu-steam.png) | ![Character creation](docs/screenshots/new-game-steam.png) |
| ![Opening dialogue](docs/screenshots/dialogue-steam.png) | ![Retest on netrecomp sr-dfhk](docs/screenshots/retest-sr-dfhk.png) |

## Documentation

- [docs/building.md](docs/building.md): building by hand, usage, hidden-desktop test runs, runtime notes
- [docs/versions.md](docs/versions.md): supported versions and their hashes
- [ROADMAP.md](ROADMAP.md), [CHANGELOG.md](CHANGELOG.md), [CONTRIBUTING.md](CONTRIBUTING.md)

## License

MIT for this repository's own code ([LICENSE](LICENSE)). Shadowrun: Dragonfall
is © Harebrained Holdings; none of its files, and nothing generated from them,
is in this repository.
