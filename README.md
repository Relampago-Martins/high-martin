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
página que documenta cada uma em `/utilidades/` (só na rede de casa, por
exemplo `http://192.168.100.11/utilidades/`).

- A cada deploy: `preparar-banco-dev` (usuário `moedas_dev`).
- Todo dia às 3h (Brasília): `backup-banco`, com `pg_dumpall` no volume
  `utilidades-backups`, guardando as 14 cópias mais recentes.

`POSTGRES_USER`, `POSTGRES_PASSWORD` e `DEV_DB_PASSWORD` precisam estar no
dashboard do Balena para o serviço `utilidades`. Para copiar dos outros
serviços: `sh scripts/variaveis-utilidades.sh`.

Os scripts ficam em `utilidades/rotinas/`, os horários em `utilidades/crontab`
e a página em `utilidades/www/index.html`. Para rodar uma rotina na mão:
`balena ssh <uuid> utilidades` e depois `rodar <rotina>`.

## Acesso de fora: Cloudflare Tunnel

O serviço `cloudflared` abre uma conexão de saída do Pi até a Cloudflare, e a
Cloudflare entrega `https://api.pharus.site` no nginx (`http://nginx:80`). Não
precisa abrir porta no roteador nem de IP fixo, e o HTTPS público é da
Cloudflare (sem certbot no Pi).

- O token do túnel fica na variável `TUNNEL_TOKEN` do dashboard do Balena,
  para o serviço `cloudflared`. Nunca no repositório.
- O destino é configurado no painel da Cloudflare (Zero Trust > Networks >
  Tunnels > Public Hostnames): `api.pharus.site` → `HTTP` `nginx:80`.
- Quem chega pelo túnel conta como "de fora" para a lista de serviços e o
  `/utilidades/`.
- Na Vercel: `API_URL` = `https://api.pharus.site/api` (Production) e
  `https://api.pharus.site/api-dev` (Preview da branch pre-prod).
