# Graph Web

The web app is a member of the root Bun workspace. Install once from the
**repository root** (there is no lockfile in this folder), then run the rest from
`apps/web` with Bun 1.4 or newer.

```bash
bun install --frozen-lockfile        # from the repository root
cd apps/web
bun run --bun dev
bun run --bun check
bun run --bun lint
bun run --bun build
bun run --bun preview
```

The dev server defaults to `http://127.0.0.1:5173`. Set `WEB_HOST` and
`WEB_PORT` in a local `.env` to override them. Vite preview defaults to
port 4173. Bun serves the production adapter output directly:

```bash
bun run start
# Choose a different port if the dev server already uses 5173
PORT=5180 bun run start
```

The Docker image for production is `docker build -f apps/web/Dockerfile --target runtime .`
from the repository root; it contains only the adapter output. Set `HOST=0.0.0.0` (the
image does) and `ORIGIN` to the public URL.

The production server uses `HOST` and `PORT`. Its defaults are
`127.0.0.1` and `5173`. The starter renders without other services.
`PUBLIC_API_BASE_URL` is optional and declared through SvelteKit's public
environment API. Keep credentials out of public variables.

```bash
bun run --bun test:unit --run --project server
bun x --bun playwright install --only-shell chromium
bun run --bun test
```

The full Vitest suite includes a Chromium component test. Use
`bun run --bun format` to apply the existing Prettier rules.
