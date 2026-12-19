#!/bin/bash
# Fast checks before a PR, from a fresh clone.
#
# Runs rustfmt, clippy and the Redis tests. When REDIS_URL is unset it starts a
# throwaway redis:8.12-alpine container on a random local port and removes it
# again. Never point REDIS_URL at a shared Redis. The doc build, coverage and
# the other upstream workflows stay in CI.
set -uo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1

failed=()
run() {
  local name="$1"
  shift
  echo
  echo "== $name"
  if "$@"; then
    echo "ok: $name"
  else
    echo "FAILED: $name"
    failed+=("$name")
  fi
}

container=""
cleanup() {
  if [ -n "$container" ]; then
    docker rm -f "$container" >/dev/null 2>&1 || true
  fi
}
trap cleanup EXIT

run "Format" cargo fmt --all -- --check
run "Clippy" cargo clippy --all-targets --all-features

if [ -z "${REDIS_URL:-}" ]; then
  if command -v docker >/dev/null 2>&1; then
    container="apalis-redis-check-$$"
    if docker run -d --rm --name "$container" \
      -p 127.0.0.1::6379 redis:8.12-alpine >/dev/null; then
      port=$(docker port "$container" 6379/tcp | head -1 | sed 's/.*://')
      export REDIS_URL="redis://127.0.0.1:${port}/?protocol=resp3"
      ready=0
      for _ in $(seq 1 30); do
        if [ "$(docker exec "$container" redis-cli ping 2>/dev/null)" = "PONG" ]; then
          ready=1
          break
        fi
        sleep 1
      done
      if [ "$ready" -ne 1 ]; then
        echo "FAILED: throwaway Redis did not answer" >&2
        exit 1
      fi
    else
      echo "FAILED: could not start the throwaway Redis" >&2
      exit 1
    fi
  else
    echo "REDIS_URL is unset and docker is not available; cannot run the Redis tests" >&2
    exit 1
  fi
fi

run "Redis tests" cargo test --all-features -- --test-threads=1

echo
if [ "${#failed[@]}" -gt 0 ]; then
  echo "Failed checks:"
  printf '  - %s\n' "${failed[@]}"
  exit 1
fi
echo "All checks passed."
