# Redis development cache

Start and verify Redis from the repository root.

```bash
docker compose up -d --wait redis
docker compose ps redis
docker compose exec -T redis redis-cli ping
docker compose exec -T redis redis-cli config get appendonly
```

The service uses Redis 8.12 on Alpine and requires a password. The container
receives `REDISCLI_AUTH` from `REDIS_PASSWORD`, so `redis-cli` inside the
container authenticates on its own. A client without the password receives
`NOAUTH`.

| Client | Address |
| --- | --- |
| Host | `127.0.0.1:6380` (override with `REDIS_PORT`) |
| Compose network | `redis:6379` |

The default host port is 6380 because a Redis already running on the machine
often owns 6379. Set `REDIS_PASSWORD` in the root `.env` before sharing the
stack. Redis reads it on every start, so changing it only needs
`docker compose up -d redis`. Host-side clients pass it as the connection
password, for example `REDISCLI_AUTH=<password> redis-cli -p 6380`.

[`redis.conf`](redis.conf) enables append-only persistence with `everysec`
fsync plus periodic snapshots. Data lives in the `redis_data` volume, which
survives `docker compose stop redis` and container replacement. To discard it
on purpose, run `docker compose rm -sf redis` and then
`docker volume rm graph_redis_data`. The configuration sets no memory limit or eviction policy.
Choose those together with the first feature that uses Redis.

No service uses Redis yet and no connection settings exist. Adopting it needs an
ADR, because Redis is outside the default stack. It is an opt-in profile (`cache`)
and is not part of `full`.
