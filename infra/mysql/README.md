# MySQL development database

One MySQL 8.4 instance holds **three databases, one per service**, each with its
own account. Start and verify it from the repository root.

```bash
docker compose up -d --wait mysql        # same as: make db
docker compose ps mysql
docker compose exec -T mysql sh -ec 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --protocol=TCP --host=127.0.0.1 --user=root --execute="SHOW DATABASES; SELECT user, host FROM mysql.user WHERE user LIKE '"'"'graph_%'"'"';"'
```

| Database | Owner | Account |
| --- | --- | --- |
| `graph_platform` | `services/api` | `graph_api` |
| `graph_engine` | `services/engine` | `graph_engine` |
| `graph_ai` | `services/ai` | `graph_ai` |

Each account has privileges on its own database only, so no service can read or
change another service's tables. There are no tables and no seed data. Each
service owns its schema and its migrations; migration notes live next to the
service (for example [`services/engine/migrations`](../../services/engine/migrations/README.md)).

## How the databases are created

[`initdb.d/01-service-databases.sh`](initdb.d/01-service-databases.sh) runs once,
when the data volume is first initialized. It reads `API_DB_PASSWORD`,
`ENGINE_DB_PASSWORD`, and `AI_DB_PASSWORD` from the container environment (set
them in the root `.env`; passwords must not contain a single quote). Changing a
password in `.env` later does **not** change an existing account; use `ALTER USER`.

A volume created by an earlier version of this repository (a single `graph`
database) will not run the script. It holds no application data, so remove it
with `docker compose rm -sf mysql` and `docker volume rm graph_mysql_data`, then
start MySQL again.

## Connecting

| From | Address |
| --- | --- |
| Host | `127.0.0.1:3307` (override with `MYSQL_PORT`) |
| Containers on the Compose network | `mysql:3306` |

The server uses `utf8mb4` and `utf8mb4_0900_ai_ci`. The `mysql_data` named volume
survives `docker compose stop mysql`, `docker compose down`, and container
replacement. The port binds to loopback only.
