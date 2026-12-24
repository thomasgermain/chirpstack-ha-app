# ChirpStack for Home Assistant

Home Assistant app repository with a fully local
[ChirpStack](https://www.chirpstack.io) v4 LoRaWAN Network Server.

The [ChirpStack app](./chirpstack) contains ChirpStack (SQLite), Redis, the
Gateway Bridge (Semtech UDP and Basic Station) and the device-profile catalog.
The web UI is in the Home Assistant sidebar. The app needs the Mosquitto broker
app. See the [documentation](./chirpstack/DOCS.md).

## Installation

1. Install and start the **Mosquitto broker** app.
2. Add this repository to Home Assistant with this button:

   [![Open your Home Assistant instance and show the add app repository dialog.](https://my.home-assistant.io/badges/supervisor_add_addon_repository.svg)](https://my.home-assistant.io/redirect/supervisor_add_addon_repository/?repository_url=https%3A%2F%2Fgithub.com%2Fthomasgermain%2Fchirpstack-ha-app)

   Or by hand: **Settings → Apps → App store → ⋮ → Repositories**, then add
   `https://github.com/thomasgermain/chirpstack-ha-app`.
3. Install **ChirpStack** from the app store, choose your `region` in the
   options, then start the app.
4. Open the web UI from the sidebar, log in with `admin` / `admin` and
   **change this password immediately**.

## Home Assistant integration

To get your devices in Home Assistant, add the official
[ChirpStack integration](https://www.home-assistant.io/integrations/chirpstack/)
(Home Assistant 2026.11 or newer):

[![Open your Home Assistant instance and start setting up the ChirpStack integration.](https://my.home-assistant.io/badges/config_flow_start.svg)](https://my.home-assistant.io/redirect/config_flow_start/?domain=chirpstack)

| Field | Value |
| --- | --- |
| Endpoint | `http://765adaf2-chirpstack:8080` (`http`, not `https`) |
| API key | Create it in the ChirpStack UI: *Network Server → API keys* |

If this address does not work, use the hostname shown on the page of the app in
Home Assistant. The address is internal: you do not need to open port 8080.

Before this, create an application with your devices in ChirpStack. See the
[documentation](./chirpstack/DOCS.md#home-assistant-integration) for all the steps.

## Backups

Home Assistant backups of this app contain secrets: the keys of your LoRaWAN
devices, the ChirpStack API secret and, with `custom_config`, the MQTT password.
Keep backup encryption enabled in Home Assistant, and do not share these files.

## Development

See [AGENTS.md](./AGENTS.md) for the project structure, the rules, the updates
and the releases.

## License

MIT. The image also contains region and Basic Station files from
[chirpstack/chirpstack-docker](https://github.com/chirpstack/chirpstack-docker)
(MIT, Orne Brocaar).
