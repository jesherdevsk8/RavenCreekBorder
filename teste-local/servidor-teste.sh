#!/bin/bash
# Servidor localhost de teste do RavenCreekBorder.
# Uso: ./servidor-teste.sh [--novo-mundo] [--reset-config]
#   --novo-mundo    apaga o mundo de teste e comeca outro
#   --reset-config  recopia os arquivos de teste-local/modelo
# Entrar no jogo: 127.0.0.1 porta 16300. Parar: Ctrl+C (ou "quit" no console).
set -e
AQUI="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
MOD="$(cd "$AQUI/../Contents/mods/RavenCreekBorder" && pwd)"
DADOS="${PZ_TESTE_DIR:-$HOME/pz-teste-ravencreek}"
G="${PZ_DIR:-$HOME/.steam/debian-installation/steamapps/common/ProjectZomboid/projectzomboid}"
NOME=rctest

for a in "$@"; do
  case "$a" in
    --novo-mundo) rm -rf "$DADOS/Saves" "$DADOS/db"; echo "mundo de teste apagado" ;;
    --reset-config) rm -f "$DADOS/Server/$NOME".ini "$DADOS/Server/${NOME}"_*.lua; echo "config de teste recopiada" ;;
    *) echo "opcao desconhecida: $a"; exit 1 ;;
  esac
done

mkdir -p "$DADOS/mods" "$DADOS/Server"
# copia (nao link): com link o servidor nao acha media/scripts do mod
rm -rf "$DADOS/mods/RavenCreekBorder"
cp -r "$MOD" "$DADOS/mods/RavenCreekBorder"
# Spawn Grace (protecao ao nascer), se estiver na pasta de mods ao lado
SG="$(dirname "$(dirname "$(dirname "$MOD")")")/../SpawnGrace/Contents/mods/SpawnGrace"
if [ -d "$SG" ]; then rm -rf "$DADOS/mods/SpawnGrace"; cp -r "$SG" "$DADOS/mods/SpawnGrace"; fi
# mapa: o mod original do Kardinal, baixado pela inscricao na Workshop
KARD="${KARDINAL_DIR:-$HOME/.steam/debian-installation/steamapps/workshop/content/108600/3769577696/mods/kardinal_ravencreek_B42}"
[ -d "$KARD" ] || { echo "Kardinal Raven Creek B42 nao encontrado em $KARD (inscreva-se na Workshop: 3769577696)"; exit 1; }
ln -sfn "$KARD" "$DADOS/mods/kardinal_ravencreek_B42"
for f in "$AQUI"/modelo/*; do
  [ -e "$DADOS/Server/$(basename "$f")" ] || cp "$f" "$DADOS/Server/"
done
# spawns so dentro da Muralha (sempre a versao do repositorio)
cp "$AQUI/../servidor/ravencreek_spawnpoints.lua" "$DADOS/Server/"

[ -x "$G/jre64/bin/java" ] || { echo "Project Zomboid nao encontrado em $G (use PZ_DIR=...)"; exit 1; }
echo "dados: $DADOS | mod: $MOD"
cd "$G"
export PATH="$G/jre64/bin:$PATH" LD_LIBRARY_PATH="$G/natives:$G/jre64/lib/amd64:$LD_LIBRARY_PATH"
exec "$G/jre64/bin/java" -cp "./:./projectzomboid.jar" -Djava.awt.headless=true \
  --enable-native-access=ALL-UNNAMED --add-exports=java.base/jdk.internal.misc=ALL-UNNAMED \
  -Xms2048m -Xmx3072m -XX:+UseZGC -Dzomboid.steam=1 -Dzomboid.znetlog=1 \
  -Djava.library.path=./:./natives/ -XX:-OmitStackTraceInFastThrow -Djava.security.egd=file:/dev/urandom \
  zombie/network/GameServer -cachedir="$DADOS" -servername "$NOME" -adminusername admin -adminpassword admin
