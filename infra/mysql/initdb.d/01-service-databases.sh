#!/bin/sh
# Creates one database and one account per service. The official MySQL image runs
# this once, when the data volume is first initialized. Each account can reach only
# its own database, so no service can read or mutate another service's tables.
#
#   graph_platform  owned by services/api     (account graph_api)
#   graph_engine    owned by services/engine  (account graph_engine)
#   graph_ai        owned by services/ai      (account graph_ai)
#
# Passwords come from the container environment and must not contain a single quote.
mysql --protocol=socket --user=root --password="$MYSQL_ROOT_PASSWORD" <<SQL
CREATE DATABASE IF NOT EXISTS graph_platform CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS graph_engine   CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE DATABASE IF NOT EXISTS graph_ai       CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;

CREATE USER IF NOT EXISTS 'graph_api'@'%'    IDENTIFIED BY '${API_DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'graph_engine'@'%' IDENTIFIED BY '${ENGINE_DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'graph_ai'@'%'     IDENTIFIED BY '${AI_DB_PASSWORD}';

GRANT ALL PRIVILEGES ON graph_platform.* TO 'graph_api'@'%';
GRANT ALL PRIVILEGES ON graph_engine.*   TO 'graph_engine'@'%';
GRANT ALL PRIVILEGES ON graph_ai.*       TO 'graph_ai'@'%';
SQL
