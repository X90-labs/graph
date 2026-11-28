# Database migrations

The engine owns the `graph_engine` database and the `graph_engine` MySQL
account. Add versioned SQL migrations here when the engine introduces its first
schema, and run them explicitly as a separate operation. No other service
reads or writes these tables.
