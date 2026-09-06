#!/usr/bin/env bash
set -e
export DB_USER="routinecraft_app"
export DB_PASSWORD=$(openssl rand -hex 24)
export DB_NAME="routinecraft_db"
export JWT_SECRET=$(openssl rand -hex 32)
export HERMES_DELIVERY_TARGET="telegram:-1003823512531:39"
export DB_PORT=5438
export APP_PORT=8085
cat > .env <<EOF
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD
DB_NAME=$DB_NAME
DB_PORT=$DB_PORT
APP_PORT=$APP_PORT
JWT_SECRET=$JWT_SECRET
HERMES_DELIVERY_TARGET=$HERMES_DELIVERY_TARGET
DATABASE_URL=postgres://${DB_USER}:${DB_PASSWORD}@127.0.0.1:${DB_PORT}/${DB_NAME}?sslmode=disable
EOF
echo "Generated .env securely (5438/8085)"
