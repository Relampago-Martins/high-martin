# FROM nginx:stable
FROM arm64v8/nginx:stable

# Remove default sites
RUN rm -rf /usr/share/nginx/html/*

# O certificado antigo (volume nginx-ssl) só serve para a 443 na rede de
# casa. O HTTPS público fica com a Cloudflare, pelo serviço cloudflared.
RUN mkdir -p /etc/letsencrypt/live

# setar arquivo de configuração do Nginx
COPY nginx.conf /etc/nginx/nginx.conf

# Página inicial (/): vazia para quem vem de fora, lista de serviços na rede de casa
COPY html/ /usr/share/nginx/html/

# Expor portas necessárias
EXPOSE 80 443

# Comando padrão para iniciar o Nginx
CMD ["nginx", "-g", "daemon off;"]
