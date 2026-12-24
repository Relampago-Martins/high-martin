#!/bin/sh
# Limpa as variáveis do device que pertencem a serviços que não existem mais
# no docker-compose.yml (por exemplo noip e db-setup) e grava o TUNNEL_TOKEN
# do Cloudflare Tunnel para o serviço cloudflared.
#
# Uso:
#   sh scripts/variaveis-balena.sh             # limpa e pede o token
#   sh scripts/variaveis-balena.sh --sem-token # só limpa
#
# O token é lido sem aparecer na tela e não vai para o histórico do shell.
# Ele fica na Cloudflare em Networking > Tunnels > high-martin > Tunnel token.
set -eu

DEVICE="${DEVICE:-13a79f5}"
cd "$(dirname "$0")/.."

# Serviços que existem hoje no compose (linhas "  nome:" logo abaixo de services:).
servicos=$(awk '/^services:/{s=1;next} /^[^ #]/{s=0} s && /^  [a-zA-Z0-9_-]+:/{sub(":","",$1); print $1}' docker-compose.yml)
echo "Serviços no compose: $(echo $servicos)"

lista=$(balena env list --device "$DEVICE" --json | SERVICOS="$servicos" python3 -c '
import json, os, sys
validos = set(os.environ["SERVICOS"].split())
for e in json.load(sys.stdin):
    s = e.get("serviceName")
    if s and s not in validos:
        print(e["id"], s, e["name"])
')

if [ -z "$lista" ]; then
    echo "Nenhuma variável de serviço antigo para apagar."
else
    echo
    echo "Variáveis de serviços que não existem mais (serão apagadas):"
    echo "$lista" | awk '{printf "  %-12s %s\n", $2, $3}'
    printf "Apagar essas variáveis? [s/N] "
    read -r resp
    if [ "$resp" = "s" ] || [ "$resp" = "S" ]; then
        echo "$lista" | while read -r id servico nome; do
            balena env rm "$id" --device --service --yes
            echo "  apagada: $servico $nome"
        done
    else
        echo "Nada apagado."
    fi
fi

[ "${1:-}" = "--sem-token" ] && exit 0

echo
printf "Cole o token do túnel (não aparece na tela) e aperte Enter: "
stty -echo 2>/dev/null || true
read -r TUNNEL_TOKEN
stty echo 2>/dev/null || true
echo
# Se colou o comando inteiro, fica só com o token (o texto que começa com eyJ).
TUNNEL_TOKEN=$(printf '%s' "$TUNNEL_TOKEN" | tr ' ' '\n' | grep '^eyJ' | tail -1 || true)
if [ -z "$TUNNEL_TOKEN" ]; then
    echo "Não achei um token (ele começa com eyJ). Nada gravado." >&2
    exit 1
fi
export TUNNEL_TOKEN
# Sem o valor na linha de comando: o CLI lê da variável de ambiente.
balena env set TUNNEL_TOKEN --device "$DEVICE" --service cloudflared --quiet
echo "TUNNEL_TOKEN gravado para o serviço cloudflared. O Balena reinicia o container sozinho."
