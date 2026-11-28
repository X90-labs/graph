# Build context is the repository root, because the API is a Bun workspace member:
#   docker build -f services/api/Dockerfile .
FROM oven/bun:1.4.0 AS base
WORKDIR /app
RUN chown bun:bun /app
# The numeric id (the `bun` user) lets Kubernetes verify runAsNonRoot.
USER 1000:1000
# Workspace manifests first so the dependency layer is cached until they change.
COPY --chown=1000:1000 package.json bun.lock bunfig.toml ./
COPY --chown=1000:1000 apps/web/package.json apps/web/package.json
COPY --chown=1000:1000 services/api/package.json services/api/package.json
COPY --chown=1000:1000 packages/contracts/package.json packages/contracts/package.json
COPY --chown=1000:1000 packages/design-system/package.json packages/design-system/package.json
ENV API_HOST=0.0.0.0 API_PORT=8080
EXPOSE 8080

FROM base AS development
RUN bun install --frozen-lockfile --ignore-scripts --filter @graph/api
COPY --chown=1000:1000 services/api services/api
WORKDIR /app/services/api
CMD ["bun", "run", "dev"]

FROM base AS runtime
ENV APP_ENV=production
RUN bun install --frozen-lockfile --ignore-scripts --production --filter @graph/api
COPY --chown=1000:1000 services/api/src services/api/src
COPY --chown=1000:1000 services/api/tsconfig.json services/api/tsconfig.json
WORKDIR /app/services/api
CMD ["bun", "src/main.ts"]
