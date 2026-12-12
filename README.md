# Altify mods

The official download source for the Altify mods for the worldsmith GTA VI trainer
(wstrainer-expanded). Only DLLs built by Altify from Altify's own repositories are published here.

| File | What it is | Source |
| --- | --- | --- |
| `worldsmith_core.dll` | wstrainer-expanded trainer core | [wstrainer-expanded](https://github.com/Altify-Developing/wstrainer-expanded) |
| `altify_mp.dll` | Altify MP, multiplayer | [altify-mp](https://github.com/Altify-Developing/altify-mp) |
| `altify_map.dll` | Altify M.A.P, the 3D map | [altify-map](https://github.com/Altify-Developing/altify-map) |
| `altify_lua.dll` | Altify Lua Executor | [altify-lua](https://github.com/Altify-Developing/altify-lua) |

The DLLs are attached to the [releases](https://github.com/Altify-Developing/altify-mods/releases).
`manifest.json` lists the newest release: each file with its version, source commit, size,
SHA-256 hash and download address. Altify MP reads it to offer missing mods to a player joining a
party. Check a download with `certutil -hashfile <file> SHA256` against `SHA-256SUMS.txt`.

## Install

1. Install the trainer from the wstrainer-expanded releases (it brings the `worldsmith.dll` loader).
2. Close the game.
3. Put `worldsmith_core.dll` where the trainer keeps its core, and the `altify_*.dll` files in the
   trainer's `plugins` folder (`mods\worldsmith\plugins` next to the emulator, or
   `%LOCALAPPDATA%\worldsmith\plugins`).
4. Start the game. Menu > Plugins lists the plugins and their versions.

Every player in one Altify MP party needs the same protocol, so update together.

The core published here carries no game data. Spawn lists the trainer reads from the game appear
as they do in a plain build.

## Licence

Each DLL is under the licence of its source repository (GPL-3.0-or-later). `publish-mods.ps1` is
the maintainer's publish script.
