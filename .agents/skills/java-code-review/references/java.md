# Java correctness and concurrency

- Trace changed inputs, including null, empty values, boundaries, and legacy data, through the real callers. Check return values, exception handling, and externally observable side effects.
- Check equality and hashing, mutable keys, ordering, numeric overflow or rounding, and time-zone assumptions when the changed logic depends on them.
- Verify ownership of streams and resources, closure on exceptional paths, and how partial work behaves on retries.
- For shared mutable state, identify who reads and writes it. Check atomicity of compound operations, visibility, lock ordering, and whether mutable values escape synchronization.
- For async changes, follow executor capacity, exception observation, cancellation, interruption, timeouts, and propagation of required context. Confirm that the relevant threads can reach the problematic interleaving.
