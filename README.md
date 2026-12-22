# Raven Creek Border

Mod para servidor que joga so em Raven Creek (Build 42). Nao traz arquivos de mapa:
usa o **Kardinal Raven Creek B42** (Workshop 3769577696) como item obrigatorio.

## O que faz

- **Cerca invisivel:** a pe, o jogador volta para a ultima posicao valida ao tentar
  sair de Raven Creek; de carro, o veiculo freia antes de sair (de re para dentro
  continua livre). Aviso com frase da lore (ex.: "A Muralha nao deixa passar.").
- **Mapa:** revela toda a area de Raven Creek no mapa e no minimapa ao entrar.
  Deixe o `MapAllKnown` do jogo desligado, senao o mapa base inteiro e revelado.
- **Lore (Quarentena de Raven Creek):** ao entrar, abre uma janela no estilo do
  Guia de Sobrevivencia (F1) com a historia da Muralha e dos Vigias; cada jogador
  pode marcar "Nao mostrar de novo" (fica salvo no personagem). A janela abre
  quando a conexao com o servidor termina. Para nao morrer lendo, use junto o mod
  **Spawn Grace** (`~/github/SpawnGrace`): invisivel ate o jogador se mexer. Os avisos da borda
  sao frases da lore, sorteadas. Textos em `Translate/*/IG_UI.json`.
- **Carta da Quarentena:** cada personagem novo recebe uma carta (item
  `Base.RCB_QuarantineLetter`, visual do bilhete do jogo); botao direito >
  "Ler a carta" abre a lore quando quiser.
- **Opcoes de sandbox** (pagina "Fronteira de Raven Creek"): fronteira ligada,
  admins ignoram a fronteira (padrao: sim, so admins saem de Raven Creek), revelar Raven Creek no mapa, mostrar a lore ao entrar.

Area (quadrados, ver `42/media/lua/shared/RavenCreekBorder_Shared.lua`): a Muralha,
x 4096-5993 / y 15104-16996, 2 quadrados para fora da cerca. Os portoes (leste
~5990,15300; sul ~5422,16993; sudoeste ~5020,16993) ficam fechados para jogadores.
Os Vigias (admins) nao tem limite: saem pelos portoes e andam no mapa base inteiro.
O mapa revela todo o Raven Creek do Kardinal, inclusive o que fica fora da muralha.
Dos 1.518 spawns do Kardinal, 154 ficam fora da muralha; `servidor/ravencreek_spawnpoints.lua`
tem so os 1.364 de dentro.

**Solo:** tambem funciona. Escolha o mapa Raven Creek B42 e o spawn de Raven Creek;
no solo nao existe Vigia, entao o jogador fica dentro da muralha. Quem nascer num
spawn do Kardinal fora da muralha e levado para dentro na hora. A carta e a lore
funcionam igual.

A checagem roda no cliente de cada jogador (OnPlayerUpdate). Com
`DoLuaChecksum=true`, todos rodam o mesmo codigo do servidor.

## Servidor

    Map=Raven Creek B42
    Mods=kardinal_ravencreek_B42;RavenCreekBorder;SpawnGrace;<outros mods>
    WorkshopItems=3769577696;<id deste mod>;<outros itens>

Copie `servidor/ravencreek_spawnpoints.lua` para a pasta `Server` do servidor
(ao lado do `.ini`) e deixe `<servidor>_spawnregions.lua` so com ele:

    function SpawnRegions()
        return {
            { name = "Raven Creek, KY", serverfile = "ravencreek_spawnpoints.lua" },
        }
    end

Sandbox: `AllowMiniMap = true`, `MapAllKnown = false`.

O `map.info` do Kardinal tem `lots=Muldraugh, KY`, entao o mapa base continua
carregado (como no servidor vanilla); os jogadores so nao saem de Raven Creek.
Alguns quintais aparecem pretos (sem chao): isso vem do port do Kardinal, nao deste mod.

## Teste local (servidor localhost)

Precisa estar inscrito no Kardinal Raven Creek B42 na Steam.

    ~/github/RavenCreekBorder/teste-local/servidor-teste.sh               # liga
    ~/github/RavenCreekBorder/teste-local/servidor-teste.sh --novo-mundo  # mundo novo

- Dados: `~/pz-teste-ravencreek` (fora do mod). Config base em `teste-local/modelo/`.
- No jogo: Entrar no servidor, IP `127.0.0.1`, porta `16300`. Admin local: `admin`/`admin`
  (como admin voce passa pela cerca; para testar a cerca, entre com outro usuario
  ou desligue "Admins ignoram a fronteira").
- O `teste-local/` fica fora de `Contents/`, entao nao vai para a Workshop
  (o uploader recusa `.sh`).

## Workshop

`workshop.txt` com `visibility=unlisted`. Creditos: mapa Raven Creek de DavidBlane,
port B42 da equipe Kardinal.
