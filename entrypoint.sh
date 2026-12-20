#!/bin/bash
set -e

if [ "${1:-serve}" = "serve" ]; then
    if [ -z "${VSCODE_SERVE_TOKEN:-}" ]; then
        VSCODE_SERVE_TOKEN="$(head -c 24 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 32)"
        echo "VSCODE_SERVE_TOKEN not set, generated a random one: ${VSCODE_SERVE_TOKEN}"
    fi
    exec code serve-web \
        --host "${VSCODE_HOST:-0.0.0.0}" \
        --port "${VSCODE_PORT:-8000}" \
        --connection-token "${VSCODE_SERVE_TOKEN}" \
        --accept-server-license-terms
fi

exec "$@"
