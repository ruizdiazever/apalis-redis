---
name: verify
description: Check an apalis-redis change by running its real Redis tests against a throwaway Redis and showing the result. Use before calling any change done.
---

# Verify an apalis-redis change

Use a throwaway Redis only. Never point `REDIS_URL` at a shared or production
Redis.

## Run the checks

```bash
bash scripts/check.sh
```

It runs `cargo fmt --all -- --check`, clippy, and the Redis tests. When
`REDIS_URL` is unset it starts a throwaway `redis:8.12-alpine` container on a
random local port and removes it afterwards.

To run one test against your own throwaway Redis:

```bash
docker run -d --rm --name apalis-redis-verify -p 127.0.0.1::6379 redis:8.12-alpine
port=$(docker port apalis-redis-verify 6379/tcp | head -1 | sed 's/.*://')
REDIS_URL="redis://127.0.0.1:${port}/?protocol=resp3" \
  cargo test --all-features <name> -- --test-threads=1
docker rm -f apalis-redis-verify
```

The Redis-backed tests live in `src/lib.rs`. Run the whole suite before you
call the change done.

## Try the edges

Also show one case that should fail or stay consistent: a task whose lease
expires, a worker that shuts down while tasks are in flight, or a queue that
mixes set and zset states. Show the assertion that covers it.

## Done means

You showed the command, exit code and relevant output. If a check is wrong or
something blocks you, say what; don't work around a failing check.
