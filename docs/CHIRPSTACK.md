# ChirpStack v4 variant (follow-up, not yet built)

Status: **documented only**. It has not been built or tested on Railway.

## Idea

Add a LoRaWAN network server to the IoT stack. ChirpStack publishes decoded uplinks as MQTT events, which the existing Telegraf `mqtt_consumer` can read into InfluxDB, so Grafana and Node-RED work unchanged.

## Services

| Service | Image | Notes |
|---|---|---|
| ChirpStack | `chirpstack/chirpstack:4` (pin a patch version) | Web UI/API on 8080, config via `chirpstack/*.toml` and `CHIRPSTACK_*` env vars |
| Postgres | `ghcr.io/railwayapp-templates/postgres-ssl:18` | needs the `pg_trgm` extension (`CREATE EXTENSION pg_trgm;`) |
| Redis | pinned `redis` image | ChirpStack device sessions |
| Mosquitto | reused from this stack | ChirpStack integration publishes to `application/+/device/+/event/up` |

## Constraints on Railway

* **No UDP.** The classic Semtech UDP packet forwarder cannot reach ChirpStack Gateway Bridge. Use gateways that speak MQTT (ChirpStack Gateway Bridge in MQTT mode, Basic Station via the Gateway Bridge, or the MQTT forwarder) against the Mosquitto TCP proxy. This is the main limitation.
* ChirpStack needs the region configuration (e.g. `eu868`) in its config files; ship them in the image.
* Generate the API secret (`CHIRPSTACK_API__SECRET`) and the Postgres/Redis credentials as Railway variables, referenced like in the main template.

## Wiring sketch

* `CHIRPSTACK_POSTGRESQL__DSN=postgres://${{Postgres.PGUSER}}:${{Postgres.PGPASSWORD}}@${{Postgres.RAILWAY_PRIVATE_DOMAIN}}:5432/${{Postgres.PGDATABASE}}?sslmode=disable`
* `CHIRPSTACK_REDIS__SERVERS=redis://:${{Redis.REDISPASSWORD}}@${{Redis.RAILWAY_PRIVATE_DOMAIN}}:6379`
* `CHIRPSTACK_INTEGRATION__MQTT__SERVER=tcp://${{Mosquitto.RAILWAY_PRIVATE_DOMAIN}}:1883` with `MQTT_USER`/`MQTT_PASS`
* Telegraf: second `mqtt_consumer` on `application/+/device/+/event/up` with `data_format = "json"`.

## Expected effort

About 3 additional services (≈ +0.4–0.6 GB RAM) and a separate template or a Railway "variant" of this one.
