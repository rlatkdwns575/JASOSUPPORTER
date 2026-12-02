#!/usr/bin/env bash
# RunPod GPU Pod 안에서 Ollama + 베이스 모델을 준비한다.
# 사용:
#   bash deploy/runpod_setup_ollama.sh
#   bash deploy/runpod_setup_ollama.sh qwen2.5:7b-instruct
set -euo pipefail

MODEL="${1:-qwen2.5:7b-instruct}"
HOST="${OLLAMA_HOST:-0.0.0.0:11434}"

echo "==> Ensuring Ollama is installed"
if ! command -v ollama >/dev/null 2>&1; then
  curl -fsSL https://ollama.com/install.sh | sh
fi

echo "==> Starting Ollama on ${HOST}"
export OLLAMA_HOST="${HOST}"
# 이미 떠 있으면 재시작하지 않음
if ! curl -fsS "http://127.0.0.1:11434/api/tags" >/dev/null 2>&1; then
  nohup ollama serve >/tmp/ollama-serve.log 2>&1 &
  sleep 3
fi

echo "==> Pulling model: ${MODEL}"
ollama pull "${MODEL}"

echo "==> Models available:"
ollama list

echo ""
echo "Next (optional custom coach):"
echo "  ollama create jaso-coach -f /path/to/Modelfile"
echo ""
echo "Expose RunPod HTTP port 11434, then set Railway:"
echo "  OLLAMA_BASE_URL=https://<YOUR_RUNPOD_PROXY>"
echo "  OLLAMA_MODEL=${MODEL}   # or jaso-coach after create"
echo ""
echo "Verify:"
echo "  curl https://<YOUR_RUNPOD_PROXY>/api/tags"
