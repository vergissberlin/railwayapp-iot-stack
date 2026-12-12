#!/usr/bin/env bash
# End-to-end check: authenticated MQTT publish -> Telegraf -> InfluxDB -> Grafana, plus Node-RED login.
# Requires a running `docker compose up` stack and the variables from .env.
set -euo pipefail
cd "$(dirname "$0")/.."
set -a; . ./.env; set +a

wait_for() { # name, command...
  local name="$1"; shift
  for _ in $(seq 1 60); do "$@" >/dev/null 2>&1 && { echo "ok: $name"; return 0; }; sleep 3; done
  echo "FAIL: $name" >&2; return 1
}

wait_for "influxdb health" curl -fs http://localhost:8086/health
wait_for "grafana health" curl -fs http://localhost:3000/api/health
wait_for "node-red healthz" curl -fs http://localhost:1880/healthz
pub() { docker compose exec -T mosquitto mosquitto_pub -h localhost "$@"; }

# anonymous access must be rejected
if pub -t iot/anon/telemetry -m '{"temperature":1}' 2>/dev/null; then echo "FAIL: anonymous publish accepted" >&2; exit 1; fi
echo "ok: anonymous publish rejected"
# wrong password must be rejected
if pub -u "$MQTT_USER" -P wrong -t iot/anon/telemetry -m '{"temperature":1}' 2>/dev/null; then echo "FAIL: bad password accepted" >&2; exit 1; fi
echo "ok: wrong password rejected"

sleep 5
for i in 1 2 3; do
  pub -u "$MQTT_USER" -P "$MQTT_PASS" -q 1 -t iot/ci-device/telemetry -m '{"temperature": 22.5, "humidity": 41}'
  sleep 2
done
echo "ok: authenticated publish"

flux='from(bucket: "'"$INFLUXDB_BUCKET"'") |> range(start: -10m) |> filter(fn: (r) => r._measurement == "telemetry" and r.device == "ci-device" and r._field == "temperature") |> last()'
found=""
for _ in $(seq 1 20); do
  out=$(curl -fs -X POST "http://localhost:8086/api/v2/query?org=$INFLUXDB_ORG" -H "Authorization: Token $INFLUXDB_TOKEN" -H 'Content-Type: application/vnd.flux' -H 'Accept: application/csv' --data "$flux" || true)
  if echo "$out" | grep -q "22.5"; then found=1; break; fi
  sleep 3
done
[ -n "$found" ] || { echo "FAIL: message not found in InfluxDB" >&2; exit 1; }
echo "ok: message landed in InfluxDB"

curl -fs -u "admin:$GRAFANA_PASSWORD" http://localhost:3000/api/datasources/uid/influxdb-iot/health | grep -q '"status":"OK"' && echo "ok: grafana datasource healthy" || { echo "FAIL: grafana datasource" >&2; exit 1; }
curl -fs -u "admin:$GRAFANA_PASSWORD" http://localhost:3000/api/dashboards/uid/iot-overview | grep -q 'IoT Overview' && echo "ok: dashboard provisioned" || { echo "FAIL: dashboard" >&2; exit 1; }
# query through Grafana
now=$(date +%s)000
body='{"queries":[{"refId":"A","datasource":{"uid":"influxdb-iot","type":"influxdb"},"query":"from(bucket: v.defaultBucket) |> range(start: -10m) |> filter(fn: (r) => r._measurement == \"telemetry\" and r.device == \"ci-device\")","maxDataPoints":100,"intervalMs":1000}],"from":"now-10m","to":"now"}'
curl -fs -u "admin:$GRAFANA_PASSWORD" -H 'Content-Type: application/json' -X POST http://localhost:3000/api/ds/query --data "$body" | grep -q 'ci-device' && echo "ok: data visible via Grafana query" || { echo "FAIL: grafana query" >&2; exit 1; }

code=$(curl -s -o /dev/null -w '%{http_code}' -X POST http://localhost:1880/auth/token -d "client_id=node-red-admin&grant_type=password&scope=*&username=$NODE_RED_USERNAME&password=$NODE_RED_PASSWORD")
[ "$code" = "200" ] && echo "ok: node-red login" || { echo "FAIL: node-red login ($code)" >&2; exit 1; }
echo "ALL CHECKS PASSED"
