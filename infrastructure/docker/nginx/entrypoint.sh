#!/bin/sh
set -eu

STOREFRONT_DOMAIN="${STOREFRONT_DOMAIN:-hanbi.vn}"
ADMIN_DOMAIN="${ADMIN_DOMAIN:-admin.hanbi.vn}"

STOREFRONT_CERT="/etc/letsencrypt/live/${STOREFRONT_DOMAIN}/fullchain.pem"
STOREFRONT_KEY="/etc/letsencrypt/live/${STOREFRONT_DOMAIN}/privkey.pem"

if [ -f "/etc/letsencrypt/live/${ADMIN_DOMAIN}/fullchain.pem" ]; then
  ADMIN_CERT="/etc/letsencrypt/live/${ADMIN_DOMAIN}/fullchain.pem"
  ADMIN_KEY="/etc/letsencrypt/live/${ADMIN_DOMAIN}/privkey.pem"
else
  ADMIN_CERT="${STOREFRONT_CERT}"
  ADMIN_KEY="${STOREFRONT_KEY}"
fi

render_proxy_locations() {
  UPSTREAM="$1"
  cat <<EOF
    client_max_body_size 20m;
    resolver 127.0.0.11 valid=30s ipv6=off;
    set \$upstream_target "http://${UPSTREAM}";

    location /api/ {
        set \$api_target "http://api:3000";
        proxy_pass \$api_target;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }

    location /socket.io/ {
        set \$api_target "http://api:3000";
        proxy_pass \$api_target;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 86400s;
    }

    location / {
        proxy_pass \$upstream_target;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
    }
EOF
}

render_security_headers() {
  cat <<'EOF'
    add_header Strict-Transport-Security "max-age=31536000" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Permissions-Policy "camera=(), microphone=(), geolocation=(self)" always;
EOF
}

render_config() {
  cat <<'EOF' > /etc/nginx/conf.d/default.conf
server_tokens off;
gzip on;
gzip_vary on;
gzip_min_length 1024;
gzip_types text/plain text/css application/json application/javascript text/xml application/xml text/javascript image/svg+xml;
EOF

  if [ -f "${STOREFRONT_CERT}" ] && [ -f "${STOREFRONT_KEY}" ]; then
    echo "[nginx] SSL certificates found. Enabling HTTPS for ${STOREFRONT_DOMAIN} and ${ADMIN_DOMAIN}."
    cat <<EOF >> /etc/nginx/conf.d/default.conf

server {
    listen 80;
    server_name ${STOREFRONT_DOMAIN} ${ADMIN_DOMAIN};

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    location / {
        return 301 https://\$host\$request_uri;
    }
}

server {
    listen 443 ssl;
    http2 on;
    server_name ${STOREFRONT_DOMAIN};

    ssl_certificate ${STOREFRONT_CERT};
    ssl_certificate_key ${STOREFRONT_KEY};
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers off;

$(render_security_headers)
$(render_proxy_locations "storefront:3006")
}

server {
    listen 443 ssl;
    http2 on;
    server_name ${ADMIN_DOMAIN};

    ssl_certificate ${ADMIN_CERT};
    ssl_certificate_key ${ADMIN_KEY};
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers off;

$(render_security_headers)
$(render_proxy_locations "admin-web:3005")
}
EOF
  else
    echo "[nginx] SSL certificates not found yet. Starting in HTTP bootstrap mode for ACME challenge."
    cat <<EOF >> /etc/nginx/conf.d/default.conf

server {
    listen 80;
    server_name ${STOREFRONT_DOMAIN};

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

$(render_proxy_locations "storefront:3006")
}

server {
    listen 80;
    server_name ${ADMIN_DOMAIN};

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

$(render_proxy_locations "admin-web:3005")
}
EOF
  fi
}

render_config

# Reload every 6 hours to pick up renewed certificates from Certbot
(
  while :; do
    sleep 6h &
    wait $!
    render_config
    nginx -t && nginx -s reload || true
  done
) &

exec nginx -g "daemon off;"
