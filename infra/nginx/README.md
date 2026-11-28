# Nginx development gateway

An optional gateway for local integration. It serves no desktop or mobile
application. On Kubernetes an Ingress replaces it
([guide](../../docs/deployment/kubernetes.md)).

```bash
docker compose up -d nginx               # same as: make gateway
docker compose exec -T nginx nginx -t
curl -fsS http://127.0.0.1:8088/gateway-health
```

| External path | Upstream |
| --- | --- |
| `/gateway-health` | Local Nginx health response |
| `/api/` | `api:8080`, path preserved (for example `/api/v1/health`) |
| `/` | `web:5173` |

Only `services/api` and the web app are published. The engine and the AI service
are internal and are deliberately **not** routed; reach them directly on their
loopback ports during development, or through `services/api` once it calls them.

Nginx looks up upstreams through Docker DNS at request time, so it starts on its
own. An upstream that is not running returns `502` on its route while
`/gateway-health` keeps working. Start the upstreams you need: `docker compose up -d
web api nginx`. Proxy headers, a 3 second connect timeout, 60 second send and read
timeouts, HTTP/1.1, and WebSocket upgrades (for the Vite dev server) are set in
[`conf.d/default.conf`](conf.d/default.conf). Access and error logs go to stdout and
stderr. Response buffering is off on `/api/` for future streaming.

For a custom hostname, allow it in Vite with a specific entry such as the
`__VITE_ADDITIONAL_SERVER_ALLOWED_HOSTS` environment variable in the web container.
