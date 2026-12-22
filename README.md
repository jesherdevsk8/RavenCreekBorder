# Raven Creek Border

Mod for **Project Zomboid Build 42**: play only in Raven Creek. Players cannot leave the Raven Creek map, admins (the Watchers) can go anywhere, Raven Creek starts revealed on the map, and a lore window tells the story of the Raven Creek Quarantine. Works in **singleplayer and multiplayer**.

It has no map files: it requires **Kardinal Raven Creek B42** (Workshop 3769577696). Raven Creek map by DavidBlane, B42 port by the Kardinal team.

> Portugues mais abaixo.

![preview](preview.png)

## Features

- **Border:** players roam all of Raven Creek (the town wall gates are open, the south town and the woods included) but cannot leave the map. On foot they are sent back to the last valid spot; by car the vehicle brakes before leaving (reverse back in is free). A random lore line shows up (e.g. "The Wall won't let me through.").
- **Watchers:** admins ignore the border and can travel the whole vanilla map. It works as soon as the role changes, no relog needed.
- **Map:** all of Raven Creek starts revealed on the world map and minimap. Keep the vanilla `MapAllKnown` off, or the whole vanilla map is revealed.
- **Lore (Raven Creek Quarantine):** a window in the style of the Survival Guide (F1) opens on join, once the connection to the server is done. Players can tick "Don't show again"; the server keeps that choice per account. Pair it with **Spawn Grace** so players stay safe while reading.
- **Quarantine Letter:** every new character gets a letter (`Base.RCB_QuarantineLetter`); right-click, "Read the letter" opens the lore again.
- **Singleplayer:** there are no Watchers, so the player stays inside Raven Creek too.

Languages: English, Portuguese (BR). Other languages fall back to English.

Current version: **1.0.0** - see [CHANGELOG.md](CHANGELOG.md).

## Sandbox options (page "Raven Creek Border")

| Option | Default | What it does |
|---|---|---|
| `RavenCreekBorder.Enabled` | true | turns the border on |
| `RavenCreekBorder.AdminBypass` | true | admins ignore the border |
| `RavenCreekBorder.RevealMap` | true | reveals Raven Creek on the map |
| `RavenCreekBorder.ShowLore` | true | opens the lore window on join |

## Area

All Kardinal Raven Creek cells: x 16-27 / y 59-70 plus the north strip x 24-25 / y 56-58 (see `42/media/lua/shared/RavenCreekBorder_Shared.lua`). All 1,518 Kardinal spawns are inside.

## Server setup

    Map=Raven Creek B42
    Mods=kardinal_ravencreek_B42;RavenCreekBorder;SpawnGrace;<other mods>
    WorkshopItems=3769577696;<this mod's Workshop ID>;<Spawn Grace ID>;<other items>

`<server>_spawnregions.lua`, with only Raven Creek:

    function SpawnRegions()
        return {
            { name = "Raven Creek, KY", file = "media/maps/Raven Creek B42/spawnpoints.lua" },
        }
    end

Sandbox: `AllowMiniMap = true`, `MapAllKnown = false`.

The Kardinal `map.info` has `lots=Muldraugh, KY`, so the vanilla map stays loaded (like on a vanilla server); players just cannot leave Raven Creek. Some yards look black (no ground): that comes from the Kardinal port, not from this mod.

The border check runs on each player's client (`OnPlayerUpdate`). With `DoLuaChecksum=true` everyone runs the server's code.

## Local test (localhost server)

Needs a Steam subscription to Kardinal Raven Creek B42.

    ~/github/RavenCreekBorder/teste-local/servidor-teste.sh               # start
    ~/github/RavenCreekBorder/teste-local/servidor-teste.sh --novo-mundo  # new world

- Data: `~/pz-teste-ravencreek` (outside the mod). Base config in `teste-local/modelo/`.
- In game: Join server, IP `127.0.0.1`, port `16300`. Local admin: `admin`/`admin`.
- `teste-local/` is outside `Contents/`, so it is not uploaded to the Workshop.

## License

[MIT](LICENSE). Project Zomboid and its assets belong to The Indie Stone. The Raven Creek map belongs to its authors (DavidBlane, Kardinal team) and is not part of this mod; this license covers only this mod's own files.

---

# Raven Creek Border (PT-BR)

Mod para **Project Zomboid Build 42**: jogar so em Raven Creek. Os jogadores nao saem do mapa de Raven Creek, os admins (os Vigias) vao para qualquer lugar, Raven Creek comeca revelado no mapa e uma janela conta a historia da Quarentena de Raven Creek. Funciona no **solo e no multiplayer**.

Nao traz arquivos de mapa: precisa do **Kardinal Raven Creek B42** (Workshop 3769577696).

## O que faz

- **Borda:** o jogador anda por todo o Raven Creek (portoes da muralha abertos, cidade do sul e mata inclusas), mas nao sai do mapa. A pe volta para a ultima posicao valida; de carro o veiculo freia antes de sair (de re para dentro continua livre). Aparece uma frase da lore ("A Muralha nao deixa passar.").
- **Vigias:** admins ignoram a borda e andam no mapa base inteiro, na hora, sem relogar.
- **Mapa:** todo o Raven Creek comeca revelado no mapa e no minimapa. Deixe o `MapAllKnown` desligado.
- **Lore:** janela no estilo do Guia de Sobrevivencia (F1) ao entrar. "Nao mostrar de novo" fica salvo no servidor, por conta. Use junto o **Spawn Grace** para ninguem morrer lendo.
- **Carta da Quarentena:** todo personagem novo recebe a carta; botao direito > "Ler a carta" abre a lore.
- **Solo:** nao existe Vigia, entao o jogador tambem fica dentro de Raven Creek.

## Autor

Swamp Loco

## Licenca

[MIT](LICENSE). O mapa de Raven Creek e dos seus autores (DavidBlane, equipe Kardinal) e nao faz parte deste mod.
