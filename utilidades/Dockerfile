# Mesma imagem do Postgres de produção: o pg_dumpall precisa ser da mesma
# versão (ou mais nova) que o servidor. Para testar num PC x86, passe
# --build-arg BASE=postgres:16.2-alpine3.18.
ARG BASE=arm64v8/postgres:16.2-alpine3.18
FROM ${BASE}

# busybox-extras traz o httpd que serve a página de documentação.
# O crond já vem no busybox.
RUN apk add --no-cache busybox-extras

COPY rodar entrypoint.sh /usr/local/bin/
COPY rotinas/ /usr/local/bin/rotinas/
COPY crontab /etc/crontabs/root
COPY www/ /www/
RUN chmod +x /usr/local/bin/rodar /usr/local/bin/entrypoint.sh /usr/local/bin/rotinas/*

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
