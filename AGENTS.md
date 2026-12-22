# AGENTS.md

Guide for AI coding agents working on this repository, whatever the tool or model. Read it before changing anything. For what the mod does, see [README.md](README.md). For release history, see [CHANGELOG.md](CHANGELOG.md).

## Project

**Raven Creek Border** is a Project Zomboid **Build 42** mod in Lua for servers (and solo games) that play only in Raven Creek. It keeps players inside the Kardinal Raven Creek map, lets admins (the Watchers) go anywhere, reveals Raven Creek on the map, and shows the Raven Creek Quarantine lore (window on join + Quarantine Letter item).

- Mod ID: `RavenCreekBorder`
- Steam Workshop ID: not published yet
- Requires `kardinal_ravencreek_B42` (Workshop 3769577696). **This mod has no map files.** Never copy, patch or redistribute the map: the maintainer dropped that path (no permission to redistribute, and the black yards come from the port itself).
- This repository **is** the Workshop upload folder. The in-game uploader sends only `Contents/`, `preview.png` and `workshop.txt`. `teste-local/` stays out of `Contents/` (the uploader rejects `.sh`).

## Working with the maintainer

- Talk to the maintainer in **Brazilian Portuguese**. Write commits, code identifiers and repository docs in **English**. Lore texts exist in EN and PT-BR.
- Commit, push, tag or publish only when the maintainer asks.
- Never change the production server (`ssh jow`) without the maintainer's approval.

## Local setup

- The real folder is `~/Zomboid/Workshop/RavenCreekBorder`. `~/github/RavenCreekBorder` is a symlink to it.
- Never make the folder the game reads a symlink: PZ fails to load `media/scripts/*.txt` through one. The test script copies the mod into the server data for that reason.
- Local server: `teste-local/servidor-teste.sh` (port 16300, RCON 27016 / `rctest`, data in `~/pz-teste-ravencreek`).
- Client log: `~/Zomboid/Logs/*DebugLog.txt`. Server client-command log: `~/pz-teste-ravencreek/Logs/*cmd.txt`.

## Design decisions (keep them)

- Border = the Kardinal map edge (`RCB.AREAS`), not the town wall. The maintainer tried the wall line and rejected it.
- Watchers = admins: `isAdmin()` or a role with `Capability.ChangeAndReloadServerOptions`. Sandbox `AdminBypass` defaults to true.
- In MP the server ignores client commands until the connection is fully set up (can be over a minute after the character appears). The client sends `hello` every 3 s until the server answers `welcome`; only then does it give the letter and open the lore.
- "Don't show again" is stored on the server in global ModData (`RavenCreekBorder_LoreHidden`, per username): the character's modData was not kept in MP.
- No invisibility here: spawn protection belongs to the separate **Spawn Grace** mod.

## Workflow and releases

`MAJOR.MINOR.PATCH`: a fix bumps PATCH, a new feature bumps MINOR. Keep fixes and features in separate releases.

1. Set `version` and `modversion` in **both** `Contents/mods/RavenCreekBorder/mod.info` and `Contents/mods/RavenCreekBorder/42/mod.info`.
2. In `CHANGELOG.md`, add `## X.Y.Z - YYYY-MM-DD` with **Added** and/or **Fixed** lists.
3. Update `Current version` in `README.md`, and the EN/PT-BR descriptions in `README.md` and `workshop.txt` if behavior changed.
4. Commit with the message `Release X.Y.Z`.
5. The maintainer uploads to the Workshop from the game and tests on their server.
6. Create the annotated tag `vX.Y.Z` (message `Raven Creek Border X.Y.Z`) on the release commit.
7. Commit the `id=` line the uploader writes into `workshop.txt`. Without it, the next upload creates a new Workshop item.

Commits: English, imperative subject line, optional body that says why. One logical change per commit.
