#!/bin/sh
# Renova o certificado do pharus.sytes.net em segundo plano.
# O certbot só renova quando faltam menos de 30 dias, então rodar a cada 12h
# é barato. A validação usa o webroot /usr/share/nginx/html, servido pelo
# "location /" do nginx.conf. Os certificados ficam no volume nginx-ssl.
(
    sleep 60  # espera o nginx subir
    while :; do
        certbot renew --cert-name pharus.sytes.net --quiet \
            --deploy-hook "nginx -s reload"
        sleep 43200
    done
) &
