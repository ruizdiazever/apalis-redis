# apalis-redis

BERLi's fork of [apalis-dev/apalis-redis](https://github.com/apalis-dev/apalis-redis),
the background task queue on Redis. Keep the diff from upstream small;
user-visible changes go in `CHANGELOG.md`.

Before calling a change done, run `bash scripts/check.sh` and show its output.
The Redis verification is [.claude/skills/verify/SKILL.md](.claude/skills/verify/SKILL.md).

## Commands

```bash
bash scripts/check.sh                              # fmt, clippy and the Redis tests
cargo fmt --all -- --check
cargo clippy --all-targets --all-features
REDIS_URL=redis://127.0.0.1:<port>/?protocol=resp3 cargo test --all-features -- --test-threads=1
```

The tests need a real Redis; `scripts/check.sh` starts a throwaway one when
`REDIS_URL` is unset. Never point `REDIS_URL` at a shared Redis.
