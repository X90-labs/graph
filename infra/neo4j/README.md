# Neo4j graph database

An optional graph database for the engine's future graph persistence. It is an
opt-in Compose profile (`graphdb`) and is **not** part of `full`. **No service uses
it yet** and no connection settings exist. A service may adopt it only after an ADR
([ADR 0007](../../docs/adr/0007-optional-graph-stores.md),
[ADR 0009](../../docs/adr/0009-neo4j-replaces-falkordb.md)).

```bash
docker compose up -d --wait neo4j
docker compose ps neo4j
docker compose exec -T neo4j cypher-shell -a bolt://127.0.0.1:7687 -u neo4j -p "$NEO4J_PASSWORD" "RETURN 1"
```

| Client | Address |
| --- | --- |
| Host, Bolt driver protocol | `bolt://127.0.0.1:7687` (override with `NEO4J_BOLT_PORT`) |
| Host, browser UI | `http://127.0.0.1:7474` (override with `NEO4J_HTTP_PORT`) |
| Compose network | `bolt://neo4j:7687` |

Both published ports bind to loopback only. In the browser UI, connect with
`bolt://127.0.0.1:7687`, user `neo4j`, and the password below.

## What the image is

| Property | Value |
| --- | --- |
| Image | `neo4j:5.26.34`, pinned. The 5.26 line is the long-term-support line and still receives patch releases. |
| Edition | Community (GPLv3). Enterprise features such as clustering are not available. |
| Authentication | Required. User `neo4j`, password `NEO4J_PASSWORD` (8 characters or more). |
| Persistence | The `neo4j_data` volume at `/data` holds the database, `neo4j_logs` holds `/logs`. Both survive `docker compose rm` and `down`. |
| Memory | Heap fixed at 512 MiB and page cache at 256 MiB, so a development machine is not starved. Raise them for real data. |
| Server user | The JVM runs as uid 7474 (`neo4j`); the entrypoint starts as root and drops privileges. |
| Size | About 930 MB |

## The password applies once

`NEO4J_AUTH` is read **only when the data volume is first created**. Changing
`NEO4J_PASSWORD` afterwards does not change the existing user. Either change it in
Cypher (`ALTER CURRENT USER SET PASSWORD FROM 'old' TO 'new'`) or discard the volume
on purpose: `docker compose rm -sf neo4j`, then `docker volume rm graph_neo4j_data`.

## Things to decide before real use

- **License.** Neo4j Community is GPLv3. Review it before a service depends on it or
  the server is redistributed with the product.
- **Production.** Single node, no TLS, no backups, and small fixed memory. Add a
  backup plan and TLS before real data.
- **Query language.** Cypher over Bolt. Use an official driver in the service that adopts it.
- **Kubernetes.** Not included in `infra/kubernetes`. Add a StatefulSet when a service needs it.
