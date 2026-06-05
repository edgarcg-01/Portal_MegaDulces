# syntax=docker/dockerfile:1.7
# ─────────────────────────────────────────────────────────────────────────────
# Mega Dulces — Portal B2B (tienda). App Angular standalone, repo independiente.
# nginx estático que sirve el SPA + proxy de /api y del WebSocket de alertas al
# backend (servicio principal) vía $API_UPSTREAM. Build context = raíz del repo.
#
# Nota: sin BuildKit cache mounts a propósito — Railway exige que el `id` del
# cache sea el del propio servicio (s/<service-id>-...); con placeholder rompe
# el parse. Para acelerar builds, agregá los `--mount=type=cache,id=s/<ID>-npm`
# usando el Service ID real una vez creado el servicio.
# ─────────────────────────────────────────────────────────────────────────────

FROM node:20-bookworm-slim AS deps
WORKDIR /app
ENV NPM_CONFIG_LOGLEVEL=warn NPM_CONFIG_FUND=false NPM_CONFIG_AUDIT=false CI=true
COPY package*.json .npmrc ./
RUN npm ci

FROM node:20-bookworm-slim AS builder
WORKDIR /app
ENV CI=true NPM_CONFIG_LOGLEVEL=warn NPM_CONFIG_FUND=false NPM_CONFIG_AUDIT=false
COPY --from=deps /app/node_modules ./node_modules

# COPY granular: un cambio en README/nginx.conf/Dockerfile NO debe invalidar
# el cache del build de Angular (~1 min). Solo código y config de build.
COPY package*.json .npmrc angular.json tsconfig*.json ./
COPY src ./src
COPY public ./public

RUN NODE_OPTIONS="--max-old-space-size=4096" npm run build:prod

FROM node:20-slim AS runner
RUN apt-get update && \
    apt-get install -y --no-install-recommends nginx-light gettext-base tini tzdata && \
    rm -rf /var/lib/apt/lists/* && \
    ln -sf /usr/share/zoneinfo/America/Mexico_City /etc/localtime && \
    sed -i 's|pid /run/nginx.pid;|pid /tmp/nginx.pid;|' /etc/nginx/nginx.conf && \
    sed -i '/^user /d' /etc/nginx/nginx.conf && \
    chown -R node:node /var/log/nginx /var/lib/nginx /usr/share/nginx/html /etc/nginx/sites-available

# API_UPSTREAM NO tiene default a propósito: si falta, start.sh aborta con
# mensaje claro en vez de proxyar a localhost (que daría 502 silencioso).
ENV PORT=10000 \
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
