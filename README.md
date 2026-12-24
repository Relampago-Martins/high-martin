# high-martin

Este é um repositório para os contêineres que rodaram no balenaOS do meu raspberry pi 4

## Como rodar os contêineres

```shell
# para rodar os contêineres
docker compose up -d --build

# para parar os contêineres
docker compose down

# para entrar no shell do contêiner do compose
docker compose exec <nome-do-serviço> sh

```

## Como fazer o deploy no balenaOS

```shell

# para listar os dispositivos conectados
balena fleets

# para fazer o deploy no balenaOS
balena push <nome-do-app> -c
```

## Container de utilidades

O serviço `utilidades` roda as rotinas de manutenção com `crond` e serve uma
página que documenta cada uma em `https://pharus.sytes.net/utilidades/`.

- A cada deploy: `preparar-banco-dev` (usuário `moedas_dev`) e `renovar-certificado`.
- Todo dia às 3h (Brasília): `backup-banco`, com `pg_dumpall` no volume
  `utilidades-backups`, guardando as 14 cópias mais recentes.
- A cada deploy e a cada 12h: `renovar-certificado` (certbot do
  pharus.sytes.net e api.pharus.site; reinicia o nginx quando renova).

`POSTGRES_USER`, `POSTGRES_PASSWORD` e `DEV_DB_PASSWORD` precisam estar no
dashboard do Balena para o serviço `utilidades`. Para copiar dos outros
serviços: `sh scripts/variaveis-utilidades.sh`.

Os scripts ficam em `utilidades/rotinas/`, os horários em `utilidades/crontab`
e a página em `utilidades/www/index.html`. Para rodar uma rotina na mão:
`balena ssh <uuid> utilidades` e depois `rodar <rotina>`.
