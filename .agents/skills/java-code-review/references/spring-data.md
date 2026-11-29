# Spring and database review

- Follow the real Spring entry point and bean selection across affected profiles. Check validation, binding, exception mapping, and configuration defaults where contracts change.
- Trace transaction boundaries and whether calls cross the relevant proxy. Check rollback rules, propagation, isolation, and which transaction manager or data source each operation uses. Consider external side effects and retry behavior after a partial failure.
- Follow the persistence technology in the reviewed revision. For JPA, check flush timing, dirty checking, fetching, and lazy access. For Spring Data JDBC, check aggregate boundaries and child replacement. For JdbcTemplate or other SQL access, check bindings, row mapping, cardinality expectations, and affected-row counts. For reactive stacks, verify transaction context and subscription boundaries.
- Check actual database constraints, uniqueness and concurrent writes, null semantics, ordering and pagination, and indexes where changed query shapes matter. Consider supported database dialects and test database differences.
- For migrations, check existing data, compatibility with old and new application versions during rollout, lock duration, and the sequence of schema changes and backfills.
