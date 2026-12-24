# ChirpStack

[ChirpStack](https://www.chirpstack.io) v4 LoRaWAN Network Server, packaged
as a Home Assistant app, with everything needed in one container:

- **ChirpStack** (SQLite build);
- **Redis** (local, persisted in the app data);
- **ChirpStack Gateway Bridge** for **Semtech UDP** (UDP 1700) and
  **LoRa Basics Station** (port 3001, closed by default) gateways;
- the **device-profile catalog**
  ([chirpstack/chirpstack-device-profiles](https://github.com/chirpstack/chirpstack-device-profiles))
  imported at start;
- the web UI in the Home Assistant sidebar (ingress).

MQTT is provided by the **Mosquitto broker** app (required).

## Installation

1. Install and start the **Mosquitto broker** app.
2. Add this repository (Settings → Apps → App store → ⋮ → Repositories).
3. Install **ChirpStack**, review the options, start it and check the logs.
   The first start imports the device-profile catalog (about a minute).
4. Open the web UI from the sidebar and log in
   with `admin` / `admin`. **Change this password immediately.**

## Options

| Option | Default | Description |
| --- | --- | --- |
| `log_level` | `info` | ChirpStack and Gateway Bridge log level. |
| `region` | `eu868` | LoRaWAN region (ChirpStack region id, e.g. `us915_1`). Also the MQTT topic prefix. |
| `net_id` | `000000` | LoRaWAN NetID. |
| `api_secret` | *(empty)* | Signs UI sessions **and API keys**. Empty = random secret generated once and kept in the app data. Changing it invalidates all API keys. |
| `gateway_bridge_udp` | `true` | Semtech UDP packet forwarder on UDP 1700. |
| `gateway_bridge_basic_station` | `true` | LoRa Basics Station on `ws://<host>:3001`. Also open the port, see [Gateways](#gateways) (not available for `cn779` and `ism2400`). |
| `import_device_profiles` | `true` | Clone and import the device-profile catalog at every start. |
| `device_profiles_repository` | upstream catalog | Git URL to import from (e.g. your fork). |
| `device_profiles_ref` | *(empty)* | Branch, tag or commit SHA. Empty = default branch. |
| `custom_config` | `false` | Advanced: see below. |

Import failures (no network, bad ref, ...) are logged as warnings and do not
prevent ChirpStack from starting. Re-importing updates existing catalog
profiles; it does not touch profiles you created yourself.

## Gateways

- **Semtech UDP**: point the packet forwarder to `<home-assistant-ip>`, ports
  up/down `1700`.
- **Basic Station**: port 3001 is closed by default. In the app *Network*
  section, show the disabled ports, set `3001` for this port, save and restart
  the app. Then use the LNS URI `ws://<home-assistant-ip>:3001` (no TLS).

Then add the gateway (its Gateway EUI) in the ChirpStack UI.

## Home Assistant integration

Use the official [ChirpStack integration](https://www.home-assistant.io/integrations/chirpstack/)
(Home Assistant 2026.11 or newer) to get your devices in Home Assistant.

1. In the ChirpStack UI, create an application and add your devices. Use the
   device profiles of the catalog: the integration needs them to recognize the
   models.
2. In the ChirpStack UI, create an API key (*Network Server → API keys*) and
   copy it. It is shown only once.
3. In Home Assistant, go to **Settings → Devices & services → Add integration**
   and choose **ChirpStack**.
4. Fill in the form:
   - **Endpoint**: `http://<hostname>:8080`, with `http`, not `https`.
     `<hostname>` is shown on the page of this app in Home Assistant, for example
     `765adaf2-chirpstack`.
   - **API key**: the key from step 2.
5. Select the tenant and the applications.

This address is internal to Home Assistant: you do **not** need to open port 8080.

You also need an integration for your device models, see
[LoRaWAN](https://www.home-assistant.io/integrations/lorawan/).

Device events are also published on MQTT
(`application/<application_id>/device/<dev_eui>/event/<event>`, JSON).

## Web UI behind ingress

The ChirpStack UI expects to be served from `/`. Behind ingress, a small nginx
proxy in the app rewrites asset URLs and prefixes the UI's gRPC-web calls with
the ingress path. If something does not work through the sidebar, open
port 8080 (see below) and use `http://<home-assistant-ip>:8080`: it is the same UI.

## Ports

You can open, change or close the ports in the app *Network* section. An open
port is reachable from your whole local network.

| Port | Default | Open it for |
| --- | --- | --- |
| `1700/udp` | open | Gateways using Semtech UDP |
| `3001/tcp` | closed | Gateways using Basic Station |
| `8080/tcp` | closed | The web UI without the sidebar, or programs outside Home Assistant that use the API |

These ports are not encrypted. Do not forward them to the internet on your router.
Before you open port 8080, change the `admin` password.

## Custom configuration

With `custom_config: true`, the generated configuration is copied **once** to
`chirpstack/` and `chirpstack-gateway-bridge/` in the configuration folder of
the app (`/config` inside the app), and those files are then used as-is (the `region`, `net_id`, `log_level`, `api_secret` and
MQTT settings are no longer applied). Delete these folders to regenerate them.

App updates do not change these files. If something fails after an update,
regenerate them first.

## Backups

Home Assistant backups contain everything: the ChirpStack database, the API
secret, the Redis data and your custom configuration. The app keeps running
during the backup.

Redis only contains temporary data (frame logs, metrics). Its last few minutes
can be missing after a restore.

## Upstream

- ChirpStack: <https://www.chirpstack.io/docs/>
- Region and Basic Station configuration files come from
  [chirpstack/chirpstack-docker](https://github.com/chirpstack/chirpstack-docker) (MIT).
