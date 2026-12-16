#!/usr/bin/env bash
# Run pi in a container: repo mounted rw, agent config mounted rw, secrets
# passed as env vars only (never baked into the image).
set -euo pipefail

resolve() {
  local p="$1" d
  while [ -L "$p" ]; do
    d="$(cd -P "$(dirname "$p")" && pwd)"
    p="$(readlink "$p")"
    [[ $p != /* ]] && p="$d/$p"
  done
  printf '%s' "$p"
}
REPO_ROOT="$(cd "$(dirname "$(resolve "${BASH_SOURCE[0]}")")/.." && pwd)"
IMAGE="pi-coding-agent"
CONTAINER_BIN="$(if [ "$(uname -s)" = "Linux" ] && command -v nerdctl >/dev/null 2>&1; then echo "nerdctl"; else echo "podman"; fi)"

"$CONTAINER_BIN" image inspect "$IMAGE" >/dev/null 2>&1 || "$CONTAINER_BIN" build -t "$IMAGE" "$REPO_ROOT/pi"

if [ -f "$REPO_ROOT/pi/.env" ]; then
  set -a; . "$REPO_ROOT/pi/.env"; set +a
fi
if [ -f "$PWD/.env" ]; then
  set -a; . "$PWD/.env"; set +a
fi

export LINEAR_API_KEY=`pass linear/simon.simonsson@posten.no| grep c0d3: | awk '{print $2}'`

ENV_ARGS=()
for var in LINEAR_API_KEY ANTHROPIC_API_KEY OPENAI_API_KEY GOOGLE_API_KEY AZURE_OPENAI_API_KEY MISTRAL_API_KEY DATABRICKS_HOST; do
  if [ -n "${!var:-}" ]; then
    ENV_ARGS+=(-e "$var")
  fi
done

# Mount each entry of ~/.pi/agent individually, resolved on the host, so
# symlinked entries (themes, extensions, ...) don't dangle inside the container.
AGENT_MOUNTS=()
for entry in "$HOME"/.pi/agent/* "$HOME"/.pi/agent/.[!.]*; do
  [ -e "$entry" ] || continue
  AGENT_MOUNTS+=(-v "$(resolve "$entry"):/home/agent/.pi/agent/$(basename "$entry")")
done

UV_CACHE_VOLUME=uv-cache
"$CONTAINER_BIN" volume inspect "$UV_CACHE_VOLUME" >/dev/null 2>&1 || \
  "$CONTAINER_BIN" volume create "$UV_CACHE_VOLUME" >/dev/null
NPM_CACHE_VOLUME=npm-cache
"$CONTAINER_BIN" volume inspect "$NPM_CACHE_VOLUME" >/dev/null 2>&1 || \
  "$CONTAINER_BIN" volume create "$NPM_CACHE_VOLUME" >/dev/null

exec "$CONTAINER_BIN" run --rm -it \
  -e UV_PROJECT_ENVIRONMENT=/tmp/uv-venv \
  -e TERM=xterm-256color \
  -e COLORTERM=truecolor \
  --user "$(id -u):$(id -g)" \
  ${ENV_ARGS[@]+"${ENV_ARGS[@]}"} \
  -v "$PWD:/work" \
  --tmpfs /work/node_modules \
  ${AGENT_MOUNTS[@]+"${AGENT_MOUNTS[@]}"} \
  -v "$(resolve "$REPO_ROOT/pi/bender-smoking.ansi"):/home/agent/.pi/agent/bender-smoking.ansi:ro" \
  -v "$HOME/.agents:/home/agent/.agents" \
  -v "$UV_CACHE_VOLUME:/home/agent/.cache/uv" \
  -v "$NPM_CACHE_VOLUME:/home/agent/.npm" \
  -v "$HOME/.azure:/home/agent/.azure" \
  -v "$HOME/.databricks:/home/agent/.databricks" \
  -v "$(resolve "$HOME/.databrickscfg"):/home/agent/.databrickscfg" \
  -w /work \
  "$IMAGE" "$@"
