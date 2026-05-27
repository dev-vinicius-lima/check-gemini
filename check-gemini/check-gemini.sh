#!/usr/bin/env bash
set -euo pipefail

API_KEY="${GEMINI_API_KEY:?GEMINI_API_KEY nao definida}"
API_URL="https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-pro-preview:generateContent"

echo "🔍 Verificando cota da Gemini API..."
echo "Modelo: gemini-3.1-pro-preview (pago)"
echo "---"

HTTP_RESPONSE=$(curl -s -w "\n%{http_code}" -X POST \
  "$API_URL?key=$API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "contents": [{
      "parts": [{"text": "Responda apenas com a palavra: ATIVO"}]
    }]
  }')

HTTP_CODE=$(echo "$HTTP_RESPONSE" | tail -1)
BODY=$(echo "$HTTP_RESPONSE" | sed '$d')

if [ "$HTTP_CODE" = "200" ]; then
  echo "✅ Cota ATIVA - Gemini respondeu com sucesso!"
  echo "Resposta: $(echo "$BODY" | jq -r '.candidates[0].content.parts[0].text' 2>/dev/null || echo "$BODY")"
  exit 0
else
  echo "❌ Cota INATIVA ou erro na requisicao"
  echo "HTTP $HTTP_CODE"
  echo "$BODY" | jq '.' 2>/dev/null || echo "$BODY"
  exit 1
fi
