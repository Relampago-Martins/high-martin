#!/bin/sh
# Inicia o container de utilidades:
#  1. guarda as variáveis de ambiente para as rotinas do cron (o crond não
#     repassa o ambiente do container para os jobs);
#  2. sobe o httpd com a página de documentação na porta 8080;
#  3. roda as rotinas de início de deploy;
#  4. fica rodando o crond em primeiro plano.
set -eu

mkdir -p /www/status /var/log/utilidades /backups

# No Balena as variáveis do dashboard podem valer só para alguns serviços.
for var in POSTGRES_USER POSTGRES_PASSWORD DEV_DB_PASSWORD; do
    eval "valor=\${$var:-}"
    [ -n "$valor" ] || echo "AVISO: $var não chegou neste container. Defina-a no dashboard do Balena para o serviço utilidades (scripts/variaveis-utilidades.sh)."
done

umask 077
export -p > /etc/utilidades.env
umask 022

# Senha opcional na página (UTILIDADES_USUARIO e UTILIDADES_SENHA no dashboard
# do Balena). Sem elas a página fica aberta, e ela não mostra nenhum segredo.
: > /etc/httpd.conf
if [ -n "${UTILIDADES_USUARIO:-}" ] && [ -n "${UTILIDADES_SENHA:-}" ]; then
    echo "/:${UTILIDADES_USUARIO}:${UTILIDADES_SENHA}" > /etc/httpd.conf
    echo "Página de utilidades protegida por senha"
else
    echo "Página de utilidades sem senha (defina UTILIDADES_USUARIO e UTILIDADES_SENHA para proteger)"
fi
chmod 600 /etc/httpd.conf
httpd -p 8080 -h /www -c /etc/httpd.conf

# Rotinas que rodam a cada deploy (o container é recriado a cada release).
# Uma rotina com erro não impede as próximas.
(
    rodar preparar-banco-dev || true
    rodar backup-banco || true
    rodar renovar-certificado || true
) &

exec crond -f -l 8 -c /etc/crontabs
