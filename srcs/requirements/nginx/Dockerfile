FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    nginx \
    openssl \
    && rm -rf /var/lib/apt/lists/*

COPY conf/haiqbal.42.fr.crt /etc/nginx/ssl/haiqbal.42.fr.crt
COPY conf/haiqbal.42.fr.key /etc/nginx/ssl/haiqbal.42.fr.key
COPY conf/nginx.conf /etc/nginx/nginx.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]
