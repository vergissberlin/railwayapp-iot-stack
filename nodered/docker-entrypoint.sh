#!/bin/sh
set -eu

DATA_DIR="/data"

for var in NODE_RED_USERNAME NODE_RED_PASSWORD NODE_RED_CREDENTIAL_SECRET; do
    eval "value=\"\${$var:-}\""
    if [ -z "$value" ]; then
        echo "$var must be set" >&2
        exit 1
    fi
done

if [ "$(id -u)" -ne 0 ]; then
    exec "$@"
fi

mkdir -p "$DATA_DIR"
# Seed the starter flow and its MQTT credentials on the first boot only; never overwrite the user's flows.
# The credentials reference Railway variables (${MQTT_USER}/${MQTT_PASS}), so rotating them needs no flow edit.
if [ ! -f "$DATA_DIR/flows.json" ]; then
    cp /usr/src/node-red/railway-flows.json "$DATA_DIR/flows.json"
    node -e '
      const crypto = require("crypto");
      const key = crypto.createHash("sha256").update(process.env.NODE_RED_CREDENTIAL_SECRET).digest();
      const iv = crypto.randomBytes(16);
      const c = crypto.createCipheriv("aes-256-ctr", key, iv);
      const creds = {"iot-broker": {user: "${MQTT_USER}", password: "${MQTT_PASS}"}};
      const enc = iv.toString("hex") + c.update(JSON.stringify(creds), "utf8", "base64") + c.final("base64");
      require("fs").writeFileSync("/data/flows_cred.json", JSON.stringify({"$": enc}));
    '
fi
chown -R 1000:0 "$DATA_DIR"

exec su-exec 1000:0 node-red --userDir "$DATA_DIR" --settings /usr/src/node-red/railway-settings.js
