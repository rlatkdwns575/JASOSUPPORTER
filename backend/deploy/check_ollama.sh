#!/usr/bin/env bash
# Ollama(로컬/RunPod) + Railway API 헬스 확인.
# 사용:
#   bash deploy/check_ollama.sh https://xxxx.proxy.runpod.net
#   bash deploy/check_ollama.sh https://xxxx.proxy.runpod.net https://jaso-api.up.railway.app
set -euo pipefail

OLLAMA_URL="${1:-}"
API_URL="${2:-}"

if [[ -z "${OLLAMA_URL}" ]]; then
  echo "Usage: $0 <OLLAMA_BASE_URL> [RAILWAY_API_URL]"
  exit 1
fi

OLLAMA_URL="${OLLAMA_URL%/}"
echo "==> Ollama tags: ${OLLAMA_URL}/api/tags"
curl -fsS "${OLLAMA_URL}/api/tags" | head -c 2000
echo ""
echo ""

if [[ -n "${API_URL}" ]]; then
  API_URL="${API_URL%/}"
  echo "==> API health: ${API_URL}/health"
  curl -fsS "${API_URL}/health"
  echo ""
  echo ""
  echo "==> API models: ${API_URL}/models"
  curl -fsS "${API_URL}/models"
  echo ""
fi

echo "OK"
