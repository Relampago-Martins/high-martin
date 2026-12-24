# Mesma imagem do Postgres de produção: o pg_dumpall precisa ser da mesma
# versão (ou mais nova) que o servidor. Para testar num PC x86, passe
# --build-arg BASE=postgres:16.2-alpine3.18.
ARG BASE=arm64v8/postgres:16.2-alpine3.18
FROM ${BASE}

# busybox-extras traz o httpd que serve a página de documentação.
# O crond já vem no busybox. O certbot vai num ambiente virtual do Python,
# na mesma versão que emitiu o certificado (pip, não o pacote do Alpine).
RUN apk add --no-cache busybox-extras python3 \
 && python3 -m venv /opt/certbot \
 && /opt/certbot/bin/pip install --no-cache-dir --upgrade pip \
 && /opt/certbot/bin/pip install --no-cache-dir certbot \
 && ln -s /opt/certbot/bin/certbot /usr/local/bin/certbot

COPY rodar entrypoint.sh reiniciar-nginx /usr/local/bin/
COPY rotinas/ /usr/local/bin/rotinas/
COPY crontab /etc/crontabs/root
COPY www/ /www/
RUN chmod +x /usr/local/bin/rodar /usr/local/bin/entrypoint.sh /usr/local/bin/reiniciar-nginx /usr/local/bin/rotinas/*

EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
