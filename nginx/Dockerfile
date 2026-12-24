# FROM nginx:stable
FROM arm64v8/nginx:stable

# Remove default sites
RUN rm -rf /usr/share/nginx/html/*

# Os certificados (volume nginx-ssl) e a pasta do desafio do Let's Encrypt
# (volume certbot-www) são compartilhados com o container utilidades, que
# roda o certbot pelo cron e reinicia este container quando renova.
RUN mkdir -p /etc/letsencrypt/live /var/www/certbot

# setar arquivo de configuração do Nginx
COPY nginx.conf /etc/nginx/nginx.conf

# Página inicial (/): vazia para quem vem de fora, lista de serviços na rede de casa
COPY html/ /usr/share/nginx/html/

# Expor portas necessárias
EXPOSE 80 443

# Comando padrão para iniciar o Nginx
CMD ["nginx", "-g", "daemon off;"]
