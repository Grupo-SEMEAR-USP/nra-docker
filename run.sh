#!/bin/bash
# Liga o ambiente e abre um terminal nele. Rode de novo para abrir outro terminal.
# Mudou o Dockerfile? Rode ./run.sh --build
set -e
cd "$(dirname "$0")"

[ -f .env ] || { echo "Falta escolher a sua placa de vídeo: veja o passo 3 do README."; exit 1; }
source .env        # PLACA=nvidia ou PLACA=intel-amd
export USER_UID=$(id -u) USER_GID=$(id -g)

xhost +local:      # deixa o container abrir janelas
docker compose up -d "$PLACA" "$@"
docker compose exec "$PLACA" bash
