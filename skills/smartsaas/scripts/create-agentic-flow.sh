#!/usr/bin/env bash
# Usage: create-agentic-flow.sh <dataId> <flowConfigJson>
# Creates an agentic flow for a dataset. flowConfigJson: {"name":"...", "trigger":{...}, "steps":[...]}
# Requires: SMARTSAAS_BASE_URL, SMARTSAAS_API_KEY
set -e
BASE="${SMARTSAAS_BASE_URL}"
KEY="${SMARTSAAS_API_KEY}"
if [ -z "$BASE" ] || [ -z "$KEY" ]; then
  echo "Error: SMARTSAAS_BASE_URL and SMARTSAAS_API_KEY must be set."
  exit 1
fi
DATA_ID="$1"
FLOW_CONFIG="$2"
if [ -z "$DATA_ID" ] || [ -z "$FLOW_CONFIG" ]; then
  echo "Error: dataId and flowConfigJson are required."
  exit 1
fi
CURL_OPTS="-s"; case "$BASE" in *localhost*|*127.0.0.1*) CURL_OPTS="-sk" ;; esac
BODY=$(printf '{"dataId":"%s","flowConfig":%s}' "$DATA_ID" "$FLOW_CONFIG")
RES=$(curl $CURL_OPTS -w "\n%{http_code}" -X POST "${BASE}/api/agentic-flow/create" \
  -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
  -d "$BODY")
HTTP=$(echo "$RES" | tail -n1)
BODY_RES=$(echo "$RES" | sed '$d')
if [ "$HTTP" -ge 200 ] && [ "$HTTP" -lt 300 ]; then
  echo "Agentic flow created."
  echo "$BODY_RES"
else
  echo "Failed (HTTP $HTTP): $BODY_RES"
  exit 1
fi
