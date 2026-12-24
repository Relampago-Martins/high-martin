#!/bin/sh
# Copia POSTGRES_USER, POSTGRES_PASSWORD e DEV_DB_PASSWORD para o serviço
# utilidades no dashboard do Balena. No dashboard elas estão definidas só para
# alguns serviços (db, api-dev, o antigo db-setup), e o utilidades precisa delas
# para o backup e para preparar o banco de dev.
#
# As variáveis estão definidas no dispositivo, por serviço (não na fleet).
#
# Roda no computador com o balena CLI logado: sh scripts/variaveis-utilidades.sh
# Para escolher o dispositivo: DEVICE=<uuid> sh scripts/variaveis-utilidades.sh
# Não mostra os valores. O Balena reinicia o utilidades sozinho depois.
set -eu

FLEET="${FLEET:-gh_relampago_martins/high-martin}"

command -v balena >/dev/null || { echo "Instale e faça login no balena CLI"; exit 1; }
command -v jq >/dev/null || { echo "Instale o jq"; exit 1; }

DEVICE="${DEVICE:-$(balena device list --fleet "$FLEET" --json | jq -r '.[0].uuid // empty')}"
[ -n "$DEVICE" ] || { echo "Nenhum dispositivo na fleet $FLEET"; exit 1; }
echo "Dispositivo: $DEVICE"

valor_de() {  # valor_de <variável> <serviço>
    balena env list --device "$DEVICE" --service "$2" --json 2>/dev/null \
        | jq -r --arg n "$1" 'map(select(.name == $n)) | last | .value // empty'
}

for var in POSTGRES_USER POSTGRES_PASSWORD DEV_DB_PASSWORD; do
    valor=""
    for servico in db api-dev db-setup; do
        valor=$(valor_de "$var" "$servico" || true)
        [ -n "$valor" ] && break
    done
    if [ -z "$valor" ]; then
        echo "Não achei $var em db, api-dev ou db-setup. Defina na mão:"
        echo "  balena env set $var <valor> --device $DEVICE --service utilidades"
        continue
    fi
    balena env set "$var" "$valor" --device "$DEVICE" --service utilidades >/dev/null
    echo "$var copiada de $servico para utilidades"
done
