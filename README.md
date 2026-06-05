# Portal_MegaDulces

Tienda **B2B de Mega Dulces** — app Angular **standalone** (Angular CLI, sin Nx), en su
**propio repositorio** y con deploy independiente. No comparte build ni project-graph con
la app interna (monorepo `Trade_marketing`), así que nunca se rompen entre sí.

Consume el **mismo backend** (servicio principal): el nginx del contenedor proxya `/api` y
el WebSocket de alertas al backend vía `API_UPSTREAM` (mismo origen para el browser → sin CORS).

## Desarrollo
```bash
npm install
npm start            # ng serve  (http://localhost:4200)
npm run build:prod   # build de producción → dist/portal/browser
```
`src/environments/environment.ts`: `apiUrl` = `http://localhost:3334/api` en localhost, `/api` en prod.

## Estructura
- `src/app/modules/portal/` — pantallas (login, shell, home, catálogo, carrito, promos, IA, pedidos).
- `src/app/core/` — servicios (auth, theme, haptic, permissions) + interceptor + constants.
- `src/app/modules/dashboard/command-center/alerts-socket.service.ts` — WS de alertas.
- Rutas `/portal/*` (raíz → `/portal/home`).

## Deploy (Railway)
1. Servicio nuevo desde este repo (Dockerfile en la raíz, autodetectado — NO necesita `RAILWAY_DOCKERFILE_PATH`).
2. Variables:
   - `API_UPSTREAM` = URL del backend (ej. `https://<trade>.up.railway.app` o `http://<trade>.railway.internal:3333`).
   - `PORT` lo asigna Railway.
3. Dominio: ej. `pedidos.megadulces.com`.
4. (Opcional) Reemplazar `PORTAL_SERVICE_ID` en el `Dockerfile` por el Service ID real → cache de build persistente.

## Notas
- Es un fork del portal que vivía en el monorepo (`apps/view/.../portal`). Cuando este esté en
  producción, conviene remover `/portal` del monorepo para no mantener dos copias.
