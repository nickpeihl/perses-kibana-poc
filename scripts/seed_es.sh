#!/bin/sh
set -eu

ES_URL="${ES_URL:-http://elasticsearch:9200}"
INDEX="${INDEX:-kibana_sample_data_logs}"
DOCS="${DOCS:-5000}"
SPAN_DAYS="${SPAN_DAYS:-14}"
RESET_INDEX="${RESET_INDEX:-true}"

echo "Seeding Elasticsearch at ${ES_URL} (index: ${INDEX}, docs: ${DOCS}, span_days: ${SPAN_DAYS})"

curl -sSf "${ES_URL}" >/dev/null

if [ "${RESET_INDEX}" = "true" ]; then
  curl -sS -X DELETE "${ES_URL}/${INDEX}" >/dev/null || true
fi

curl -sS -X PUT "${ES_URL}/${INDEX}" \
  -H 'Content-Type: application/json' \
  -d '{
    "mappings": {
      "properties": {
        "@timestamp": { "type": "date" },
        "timestamp": { "type": "date" },
        "bytes": { "type": "long" },
        "clientip": { "type": "ip" },
        "response": {
          "type": "text",
          "fields": {
            "keyword": { "type": "keyword" }
          }
        },
        "extension": {
          "type": "text",
          "fields": {
            "keyword": { "type": "keyword" }
          }
        },
        "url": {
          "type": "text",
          "fields": {
            "keyword": { "type": "keyword" }
          }
        }
      }
    }
  }' >/dev/null || true

bulk() {
  now="$(date -u +%s)"
  span_sec="$((SPAN_DAYS * 24 * 60 * 60))"
  if [ "${DOCS}" -le 1 ]; then
    step_sec=0
  else
    step_sec="$((span_sec / (DOCS - 1)))"
  fi

  i=0
  while [ "$i" -lt "${DOCS}" ]; do
    ts_epoch="$((now - (i * step_sec)))"
    ts="$(date -u -d "@${ts_epoch}" '+%Y-%m-%dT%H:%M:%SZ')"

    case $((i % 6)) in
      0) code="200"; ext="html"; url="/"; bytes="1200"; ip="203.0.113.10" ;;
      1) code="200"; ext="css"; url="/styles/main.css"; bytes="8500"; ip="203.0.113.11" ;;
      2) code="304"; ext="js"; url="/assets/app.js"; bytes="300"; ip="203.0.113.12" ;;
      3) code="404"; ext="png"; url="/missing.png"; bytes="200"; ip="203.0.113.13" ;;
      4) code="503"; ext="json"; url="/api/search"; bytes="900"; ip="203.0.113.14" ;;
      5) code="418"; ext="txt"; url="/teapot"; bytes="42"; ip="203.0.113.15" ;;
    esac

    echo '{"index":{}}'
    echo "{\"@timestamp\":\"${ts}\",\"timestamp\":\"${ts}\",\"bytes\":${bytes},\"clientip\":\"${ip}\",\"response\":\"${code}\",\"extension\":\"${ext}\",\"url\":\"${url}\"}"

    i=$((i + 1))
  done
}

bulk | curl -sS -X POST "${ES_URL}/${INDEX}/_bulk?refresh=true" \
  -H 'Content-Type: application/x-ndjson' \
  --data-binary @- >/dev/null

echo "Seed complete."

