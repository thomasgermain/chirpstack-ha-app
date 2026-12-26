# Changelog

## 1.0.0

- Fix MQTT client ID warning of the Gateway Bridge
- Contains ChirpStack 4.20.2.
- Contains ChirpStack Gateway Bridge 4.1.1.

## 1.0.0-beta.1

- First beta release.
- ChirpStack 4.20.2 (SQLite build), ChirpStack Gateway Bridge 4.1.1,
  Home Assistant base image 3.23 (Alpine), Redis from Alpine.
- Semtech UDP (1700/udp) and Basic Station (3001/tcp) Gateway Bridges.
- MQTT through the Mosquitto broker app.
- Device-profile catalog imported at start (repository and ref configurable).
- Web UI through Home Assistant ingress. Ports 8080 and 3001 are closed by
  default.
