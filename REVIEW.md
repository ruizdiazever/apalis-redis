# Review instructions

Failure in this repo means a queued task is lost, duplicated or runs on the
wrong worker, or Redis data is left in a wrong state. That's always Important.

- A claim about behavior needs a file and a line as evidence.
- If a bug is part of a pattern, say so, so every case gets fixed.
- When a query or Lua script changes, check its atomic paths and the mixed
  set/zset states the tests cover; when worker shutdown changes, check tasks in
  flight and lease expiry.
- Keep the diff from upstream small and put user-visible changes in
  `CHANGELOG.md`.
- Skip `Cargo.lock`, generated files and anything CI already checks.
- Style and naming are a Nit. Report five of those at most.
