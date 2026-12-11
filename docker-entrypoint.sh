#!/bin/sh
set -eu

GC_DIR="/etc/nginx/gc"
CONFIG_FILE="/etc/nginx/conf.d/default.conf"

SSL_CERT_PATH="${SSL_CERT_PATH:-/etc/nginx/ssl/cert.pem}"
SSL_KEY_PATH="${SSL_KEY_PATH:-/etc/nginx/ssl/key.pem}"
SSL_ENABLED_LC="$(printf '%s' "${SSL_ENABLED:-}" | tr '[:upper:]' '[:lower:]')"

# HTTPS only when not disabled AND both files exist; otherwise plain HTTP.
if [ "$SSL_ENABLED_LC" = "false" ]; then
    cp "$GC_DIR/http.conf" "$CONFIG_FILE"
    echo "nginx mode: HTTP only on port 80 (SSL_ENABLED=false)"
elif [ -f "$SSL_CERT_PATH" ] && [ -f "$SSL_KEY_PATH" ]; then
    sed -e "s|@SSL_CERT_PATH@|$SSL_CERT_PATH|g" \
        -e "s|@SSL_KEY_PATH@|$SSL_KEY_PATH|g" \
        "$GC_DIR/https.conf" > "$CONFIG_FILE"
    echo "nginx mode: HTTPS on port 443, HTTP on port 80 redirects to HTTPS (cert: $SSL_CERT_PATH)"
else
    cp "$GC_DIR/http.conf" "$CONFIG_FILE"
    echo "nginx mode: HTTP only on port 80 (no certificate files at $SSL_CERT_PATH and $SSL_KEY_PATH)"
fi

nginx -t

exec nginx -g "daemon off;"
