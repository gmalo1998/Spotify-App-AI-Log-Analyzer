
#!/bin/sh

set -e

if [ -z "${CLERK_PUBLISHABLE_KEY:-}" ]; then
  echo "ERROR: CLERK_PUBLISHABLE_KEY is missing"
  exit 1
fi

envsubst '${CLERK_PUBLISHABLE_KEY}' \
  < /usr/share/nginx/html/config.template.js \
  > /usr/share/nginx/html/config.js

exec nginx -g 'daemon off;'
