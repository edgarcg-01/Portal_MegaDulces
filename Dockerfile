# syntax=docker/dockerfile:1.7
# ─────────────────────────────────────────────────────────────────────────────
# Mega Dulces — Portal B2B (tienda). App Angular standalone, repo independiente.
# nginx estático que sirve el SPA + proxy de /api y del WebSocket de alertas al
# backend (servicio principal) vía $API_UPSTREAM. Build context = raíz del repo.
#
# ⚠️ Reemplazar PORTAL_SERVICE_ID por el Service ID real de Railway (UUID) para
#    que el cache de build persista entre deploys (igual buildea sin eso).
# ─────────────────────────────────────────────────────────────────────────────

FROM node:20-bookworm-slim AS deps
WORKDIR /app
ENV NPM_CONFIG_LOGLEVEL=warn NPM_CONFIG_FUND=false NPM_CONFIG_AUDIT=false CI=true
COPY package*.json ./
RUN --mount=type=cache,id=s/PORTAL_SERVICE_ID-npm,target=/root/.npm \
    npm ci

FROM node:20-bookworm-slim AS builder
WORKDIR /app
ENV CI=true NPM_CONFIG_LOGLEVEL=warn NPM_CONFIG_FUND=false NPM_CONFIG_AUDIT=false
COPY --from=deps /app/node_modules ./node_modules
COPY . .
RUN NODE_OPTIONS="--max-old-space-size=4096" npm run build:prod

FROM node:20-slim AS runner
RUN --mount=type=cache,id=s/PORTAL_SERVICE_ID-apt-cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,id=s/PORTAL_SERVICE_ID-apt-lists,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean && \
    apt-get update && \
    apt-get install -y --no-install-recommends nginx-light gettext-base tini tzdata && \
    ln -sf /usr/share/zoneinfo/America/Mexico_City /etc/localtime && \
    sed -i 's|pid /run/nginx.pid;|pid /tmp/nginx.pid;|' /etc/nginx/nginx.conf && \
    chown -R node:node /var/log/nginx /var/lib/nginx /usr/share/nginx/html /etc/nginx/sites-available

ENV PORT=10000 \
    API_UPSTREAM=http://localhost:3333 \
    TZ=America/Mexico_City

WORKDIR /app
RUN chown node:node /app

COPY --from=builder --chown=node:node /app/dist/portal/browser /usr/share/nginx/html
COPY --chown=node:node             nginx.conf /etc/nginx/sites-available/default
COPY --chown=node:node --chmod=755 start.sh   ./start.sh

LABEL org.opencontainers.image.title="Mega Dulces — Portal B2B" \
      org.opencontainers.image.vendor="Mega Dulces" \
      org.opencontainers.image.licenses="UNLICENSED"

EXPOSE 10000
STOPSIGNAL SIGTERM
USER node
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["sh", "./start.sh"]
