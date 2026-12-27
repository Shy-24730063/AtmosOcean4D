#!/bin/sh
set -eu
superset db upgrade
superset fab create-admin \
  --username "${ADMIN_USERNAME:-admin}" \
  --firstname "${ADMIN_FIRST_NAME:-Atmos}" \
  --lastname "${ADMIN_LAST_NAME:-Admin}" \
  --email "${ADMIN_EMAIL:-admin@example.local}" \
  --password "${ADMIN_PASSWORD}" || echo "Admin may already exist; verify credentials in Superset UI."
superset init
exec gunicorn --bind 0.0.0.0:8088 --workers 2 --worker-class gthread --threads 8 --timeout 120 "superset.app:create_app()"
