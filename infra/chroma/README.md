# Chroma vector database

Start and verify Chroma from the repository root.

```bash
docker compose up -d --wait chroma
docker compose ps chroma
curl -fsS http://127.0.0.1:8001/api/v2/heartbeat
curl -fsS http://127.0.0.1:8001/api/v2/tenants/default_tenant/databases/default_database/collections
```

The service runs the pinned `chromadb/chroma` image as an HTTP server.

| Client | Address |
| --- | --- |
| Host | `127.0.0.1:8001` (override with `CHROMA_PORT`) |
| Compose network | `chroma:8000` |

The default host port is 8001 because the AI service owns 8000. Chroma
stores its data in the `chroma_data` volume at `/data`. The volume survives
`docker compose stop chroma` and container replacement. To discard it on
purpose, run `docker compose rm -sf chroma` and then
`docker volume rm graph_chroma_data`.

This server has no authentication configured. The host port binds to loopback
only, so keep it that way. Do not publish it on a LAN or public address
without putting an authenticating proxy in front of it. The image contains
bash but no `curl`, so the Compose health check probes `/api/v2/heartbeat`
with bash's `/dev/tcp`.

No service uses Chroma yet and no connection settings exist. If the AI service
adopts it, record that in an ADR, add its settings then, and pin the `chromadb`
Python package to the same minor version as the server image. Chroma is an opt-in
profile (`vector`) and is not part of `full`.
