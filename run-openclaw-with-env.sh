#!/usr/bin/env bash
# Start OpenClaw with SMARTSAAS_BASE_URL and SMARTSAAS_API_KEY in the environment
# so the SmartSaaS scripts get them (avoids "Blocked skill env overrides").
# Set vars before running, e.g. export SMARTSAAS_BASE_URL=... SMARTSAAS_API_KEY=...
# Or copy env.example to ~/.openclaw/.env and source it.
# Usage: ./run-openclaw-with-env.sh [openclaw args...]
if [ -z "$SMARTSAAS_BASE_URL" ] || [ -z "$SMARTSAAS_API_KEY" ]; then
  echo "Set SMARTSAAS_BASE_URL and SMARTSAAS_API_KEY before running (e.g. from ~/.openclaw/.env)." >&2
  exit 1
fi
exec ollama launch openclaw --config "$@"
