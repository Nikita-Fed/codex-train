# Security, performance, testing, and architecture

- **Security.** Follow untrusted data and identity from the entry point to the affected operation. Check object-level authorization, tenant boundaries, parameter binding, sensitive logs, and error responses. Identify the actual guard and where enforcement occurs.
- **Performance.** Check query counts, result size, blocking calls and linear or worse work inside hot loops. Tie a finding to reachable volume, frequency, or resource limits.
- **Testing.** Read assertions and fixtures for the changed contract. Check realistic failure paths and whether mocks or in-memory data hide behavior that depends on transactions, framework wiring, or database semantics.
- **Architecture.** Trace dependency direction, ownership, and API or event contracts. Flag concrete compatibility breaks, duplicated side effects, or loss of an invariant at an integration boundary.
