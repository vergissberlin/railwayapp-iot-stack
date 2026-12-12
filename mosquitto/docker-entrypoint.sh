#!/bin/sh
set -eu

PASSWORD_FILE="/mosquitto/config/passwordfile"

if [ -z "${MQTT_USER:-}" ] || [ -z "${MQTT_PASS:-}" ]; then
    echo "MQTT_USER and MQTT_PASS must be set; refusing to start an unauthenticated broker" >&2
    exit 1
fi

# Mosquitto refuses to overwrite an existing password file with -c, so generate
# a fresh one in a temp dir and move it into place atomically.
password_dir="$(mktemp -d /mosquitto/config/.password.XXXXXX)"
trap 'rm -rf "$password_dir"' EXIT HUP INT TERM
mosquitto_passwd -b -c "$password_dir/passwordfile" "$MQTT_USER" "$MQTT_PASS"
chown mosquitto:mosquitto "$password_dir/passwordfile"
chmod 600 "$password_dir/passwordfile"
mv -f "$password_dir/passwordfile" "$PASSWORD_FILE"
rmdir "$password_dir"
trap - EXIT HUP INT TERM
echo "Configured MQTT password authentication for user: ${MQTT_USER}"

# Railway mounts fresh volumes as root; the broker drops privileges and must be able to persist.
if [ "$(id -u)" -eq 0 ]; then
    mkdir -p /mosquitto/data
    chown -R mosquitto:mosquitto /mosquitto/data
fi

exec "$@"
