# Build context is the repository root, because the web app is a Bun workspace member:
#   docker build -f apps/web/Dockerfile --target runtime .
#
# development  Vite dev server with hot reload. Used by Compose.
# runtime      Production server: only the adapter-bun output, no node_modules.
#              This is the image to push to a registry and run on Kubernetes.

FROM oven/bun:1.4.0 AS development
WORKDIR /app
RUN chown bun:bun /app
# The numeric id (the `bun` user) lets Kubernetes verify runAsNonRoot.
USER 1000:1000
COPY --chown=1000:1000 package.json bun.lock bunfig.toml ./
COPY --chown=1000:1000 apps/web/package.json apps/web/package.json
COPY --chown=1000:1000 services/api/package.json services/api/package.json
COPY --chown=1000:1000 packages/contracts/package.json packages/contracts/package.json
COPY --chown=1000:1000 packages/design-system/package.json packages/design-system/package.json
RUN bun install --frozen-lockfile --ignore-scripts --filter web
COPY --chown=1000:1000 apps/web apps/web
WORKDIR /app/apps/web
ENV WEB_HOST=0.0.0.0 WEB_PORT=5173
EXPOSE 5173
CMD ["bun", "run", "--bun", "dev"]

FROM development AS build
RUN bun run --bun build

FROM oven/bun:1.4.0 AS runtime
WORKDIR /app
COPY --from=build --chown=1000:1000 /app/apps/web/build ./build
USER 1000:1000
# adapter-bun reads HOST and PORT, which override the loopback default in
# vite.config.ts. Set ORIGIN to the public URL when deploying.
ENV HOST=0.0.0.0 PORT=5173
EXPOSE 5173
CMD ["bun", "./build"]
