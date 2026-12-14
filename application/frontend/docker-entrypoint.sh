#!/bin/sh

set -e

# Generate runtime configuration from environment variables
envsubst '${CLERK_PUBLISHABLE_KEY}' \
  < /usr/share/nginx/html/config.template.js \
  > /usr/share/nginx/html/config.js

# Start Nginx
exec nginx -g 'daemon off;'
