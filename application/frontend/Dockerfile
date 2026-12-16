
# Stage 1: Build frontend application
FROM node:22-alpine AS builder

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY . .

# Receive Clerk publishable key from GitHub Actions
ARG VITE_CLERK_PUBLISHABLE_KEY
ENV VITE_CLERK_PUBLISHABLE_KEY=${VITE_CLERK_PUBLISHABLE_KEY}

# Build Vite application with the actual Clerk key
RUN npm run build


# Stage 2: Production runtime
FROM nginx:alpine AS runtime

RUN apk update && apk upgrade --no-cache \
    && apk add --no-cache gettext

# Copy compiled frontend application
COPY --from=builder /app/dist /usr/share/nginx/html

# Copy runtime configuration template
COPY public/config.template.js /usr/share/nginx/html/config.template.js

# Copy Nginx configuration
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy custom entrypoint
COPY docker-entrypoint.sh /docker-entrypoint.sh

RUN chmod +x /docker-entrypoint.sh

EXPOSE 80

ENTRYPOINT ["/docker-entrypoint.sh"]
