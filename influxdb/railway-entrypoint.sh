#!/bin/bash
# Maps Railway's $PORT onto InfluxDB's bind address, then delegates to the upstream
# entrypoint so the automated DOCKER_INFLUXDB_INIT_* setup keeps working.
set -euo pipefail

port="${PORT:-8086}"
if ! [[ "${port}" =~ ^[0-9]+$ ]] || ((port < 1 || port > 65535)); then
	echo "railway-entrypoint: PORT='${port}' is not a valid port number (1-65535)" >&2
	exit 1
fi

export INFLUXD_HTTP_BIND_ADDRESS="${INFLUXD_HTTP_BIND_ADDRESS:-:${port}}"

exec /entrypoint.sh "$@"
