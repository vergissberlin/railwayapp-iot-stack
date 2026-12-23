# IoT Stack for railway.app

![Template Header](https://raw.githubusercontent.com/vergissberlin/railwayapp-iot-stack/main/template-header.svg)

Deploy a complete IoT data pipeline on railway.app with a single click: **Mosquitto** (MQTT) → **Telegraf** → **InfluxDB 2** → **Grafana**, plus **Node-RED** for flows and automation.

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/iot-stack-mqtt-telegraf-influxdb-grafana?referralCode=2_sIT9)

> Template: [railway.com/deploy/iot-stack-mqtt-telegraf-influxdb-grafana](https://railway.com/deploy/iot-stack-mqtt-telegraf-influxdb-grafana?referralCode=2_sIT9)

# Deploy and Host IoT Stack

This template deploys five services that are already connected over Railway's private network: **Mosquitto** (MQTT broker), **Telegraf** (subscribes to MQTT and writes to InfluxDB), **InfluxDB 2** (time-series database), **Grafana** (dashboards) and **Node-RED** (flows). Devices reach the broker through a Railway TCP proxy with username and password.

## About Hosting IoT Stack

Every stateful component runs as its own service with a persistent volume, a pinned image version and a health check. Grafana, Node-RED and InfluxDB get public HTTPS domains; Telegraf stays private. The InfluxDB datasource and a sample dashboard are provisioned in Grafana, and Node-RED starts with a starter flow that is already connected to the broker. All passwords and the InfluxDB token are generated at deploy time and shared between services through Railway variable references.

## Why Deploy IoT Stack on Railway

* One click instead of wiring five services, configs, credentials and volumes by hand
* Authenticated MQTT over a TCP proxy, so devices on the internet can publish with credentials
* Ready-made pipeline MQTT → Telegraf → InfluxDB → Grafana, no manual datasource setup
* Node-RED included for decoding, alerting and automation flows
* Pinned versions, Renovate update PRs and Release-Please releases

## Common Use Cases

* Collect and visualise sensor data from ESP32, Raspberry Pi or industrial gateways
* Home automation dashboards and flows
* Prototyping IoT products and proofs of concept
* Teaching MQTT, time-series databases and dashboards
* A base for LoRaWAN setups that forward to MQTT (see the ChirpStack notes)

## Dependencies for IoT Stack

| Service | Image | Port(s) | Volume |
| --- | --- | --- | --- |
| Mosquitto | `eclipse-mosquitto:2.0.23` | 1883 (TCP proxy) | `/mosquitto/data` |
| Telegraf | `telegraf:1.39.3` | 8080 (private health) | – |
| InfluxDB | `influxdb:2.7.12` | 8086 (public) | `/var/lib/influxdb2` |
| Grafana | `grafana/grafana-oss:13.0.2` | 3000 (public) | `/var/lib/grafana` |
| Node-RED | `nodered/node-red:4.1.18-22` | 1880 (public) | `/data` |

### Deployment Dependencies

* [Eclipse Mosquitto](https://mosquitto.org/), [Telegraf](https://www.influxdata.com/time-series-platform/telegraf/), [InfluxDB](https://www.influxdata.com/), [Grafana](https://grafana.com/oss/grafana/), [Node-RED](https://nodered.org/)

## ✨ Features

* Authenticated MQTT broker (Mosquitto 2.0) reachable from the internet over a **Railway TCP proxy** (Railway has no UDP, so MQTT over TCP only)
* Telegraf `mqtt_consumer` writes every device message to InfluxDB 2 (private network, no public exposure needed)
* Grafana with the InfluxDB datasource and a sample **IoT Overview** dashboard provisioned from files
* Node-RED with a protected editor and a starter flow that is already connected to the broker
* Persistent volumes for Mosquitto, InfluxDB, Grafana and Node-RED
* All credentials and the InfluxDB token are **generated at deploy time** and wired between services with Railway variable references
* All image versions are pinned (Renovate keeps them current)

## 🏗️ Architecture

```mermaid
flowchart LR
    Device(["📡 Device"]) -->|"MQTT / TCP + auth"| Proxy["Railway TCP Proxy"]
    Proxy -->|"1883"| MQ["Mosquitto"]
    MQ --> V1[("Volume /mosquitto/data")]
    MQ -->|"private network"| TG["Telegraf\nmqtt_consumer"]
    MQ -->|"private network"| NR["Node-RED"]
    TG -->|"private network"| IDB["InfluxDB 2"]
    IDB --> V2[("Volume /var/lib/influxdb2")]
    GF["Grafana"] -->|"Flux, private network"| IDB
    GF --> V3[("Volume /var/lib/grafana")]
    NR --> V4[("Volume /data")]
    User(["👤 You"]) -->|"HTTPS"| GF
    User -->|"HTTPS"| NR
    User -->|"HTTPS"| IDB
```

| Service | Image (pinned) | Public | Volume |
|---|---|---|---|
| Mosquitto | `eclipse-mosquitto:2.0.23` | TCP proxy → 1883 | `/mosquitto/data` |
| Telegraf | `telegraf:1.39.3` | no | – (stateless) |
| InfluxDB | `influxdb:2.7.12` | HTTPS (8086) | `/var/lib/influxdb2` |
| Grafana | `grafana/grafana-oss:13.0.2` | HTTPS (3000) | `/var/lib/grafana` |
| Node-RED | `nodered/node-red:4.1.18-22` | HTTPS (1880) | `/data` |

## 🐍 How to Deploy

1. Click **Deploy on Railway**. Everything is pre-filled; passwords and tokens are generated for you.
2. Wait until all five services are green.
3. Open **Mosquitto → Settings → Networking** and note the TCP proxy host and port. The credentials are the variables `MQTT_USER` / `MQTT_PASS` of the Mosquitto service.
4. Publish a test message:

```bash
mosquitto_pub -h <proxy-host> -p <proxy-port> -u <MQTT_USER> -P <MQTT_PASS> -q 1 \
  -t iot/my-device/telemetry -m '{"temperature": 21.5, "humidity": 48}'
```

5. Open Grafana (login `admin` + `GF_SECURITY_ADMIN_PASSWORD`) → Dashboards → **IoT → IoT Overview**.
6. Open Node-RED (login `NODE_RED_USERNAME` / `NODE_RED_PASSWORD`). The *IoT starter* flow is already connected to the broker; enable the *Demo sensor* inject node to simulate a device.

### Message format

Devices publish JSON to `iot/<device>/telemetry`. The device id becomes the `device` tag, every numeric JSON field becomes an InfluxDB field of the measurement `telemetry`. To use other topics or formats, edit `telegraf/telegraf.conf` (fork the repo) or change the `MQTT_TOPIC` variable of the Telegraf service.

### Variables

| Service | Variable | Purpose |
|---|---|---|
| Mosquitto | `MQTT_USER`, `MQTT_PASS` | Broker login (the broker refuses to start without them) |
| InfluxDB | `DOCKER_INFLUXDB_INIT_*` | Initial org (`iot`), bucket (`iot`), admin user, password and admin token |
| Telegraf | `MQTT_*`, `INFLUXDB_*`, `MQTT_TOPIC` | References to Mosquitto and InfluxDB (`${{Mosquitto.MQTT_PASS}}`, `${{InfluxDB.DOCKER_INFLUXDB_INIT_ADMIN_TOKEN}}`, …) |
| Grafana | `GF_SECURITY_ADMIN_*`, `INFLUXDB_*` | Admin login; datasource wiring |
| Node-RED | `NODE_RED_*`, `MQTT_*`, `INFLUXDB_*` | Editor login, credential encryption key; broker and InfluxDB values for your flows |

## 🔐 Security notes

* MQTT is plain TCP over the Railway proxy. Credentials travel unencrypted on the public internet; for sensitive deployments terminate TLS in front or keep devices on the private network.
* Telegraf and Grafana use the InfluxDB **admin token** for simplicity. Create a read/write token scoped to the bucket in InfluxDB and update the variables for production use.
* There is a single MQTT user. Add more users or ACLs by extending `mosquitto/docker-entrypoint.sh` and `mosquitto/mosquitto.conf`.

## 📦 Resource estimate

Measured idle on Railway (one sample device): Mosquitto ~2 MB, InfluxDB ~80 MB, Telegraf ~60–80 MB, Grafana ~265 MB, Node-RED ~105–130 MB RAM, CPU near 0. That is **about 0.55 GB RAM in total**, roughly **6 USD/month** of usage on Railway (memory 10 USD/GB-month plus CPU and small volumes). Usage grows with data volume and dashboards.

## 🛰️ ChirpStack (LoRaWAN) variant

A ChirpStack v4 variant (needs Postgres, Redis and the MQTT broker) is documented as follow-up in [docs/CHIRPSTACK.md](./docs/CHIRPSTACK.md).

## 📌 Status

The Railway template is [iot-stack-mqtt-telegraf-influxdb-grafana](https://railway.com/deploy/iot-stack-mqtt-telegraf-influxdb-grafana). Without the template, create the five services from this repository (root directories `mosquitto`, `telegraf`, `influxdb`, `grafana`, `nodered`).

## 🐳 Local Development

```bash
cp .env.example .env
docker compose up --build
bash tests/integration.sh   # MQTT -> Telegraf -> InfluxDB -> Grafana + Node-RED login
```

The same test runs in GitHub Actions (`.github/workflows/runtime.yml`).

<!-- footer -->
---

[![Grafana](https://img.shields.io/badge/Grafana-F46800?style=for-the-badge&logo=grafana&logoColor=white)](https://github.com/vergissberlin/railwayapp-grafana) [![InfluxDB](https://img.shields.io/badge/InfluxDB-22ADF6?style=for-the-badge&logo=influxdb&logoColor=white)](https://github.com/vergissberlin/railwayapp-influxdb) [![Mosquitto MQTT](https://img.shields.io/badge/Mosquitto%20MQTT-3C5280?style=for-the-badge&logo=eclipsemosquitto&logoColor=white)](https://github.com/vergissberlin/railwayapp-mqtt) [![Node-RED](https://img.shields.io/badge/Node-RED-8F0000?style=for-the-badge&logo=nodered&logoColor=white)](https://github.com/vergissberlin/railwayapp-nodered)
