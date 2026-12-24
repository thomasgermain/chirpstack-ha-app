# Renovate opens a PR when one of these three images has a new version.
# The next app version depends on these changes (see AGENTS.md, "Versions").

# ChirpStack built with SQLite (the chirpstack/chirpstack image is PostgreSQL only).
FROM chirpstack/chirpstack-sqlite:4.20.2 AS chirpstack
FROM chirpstack/chirpstack-gateway-bridge:4.1.1 AS gateway-bridge
FROM ghcr.io/home-assistant/base:3.23

# hadolint ignore=DL3018
RUN apk add --no-cache \
        ca-certificates \
        curl \
        git \
        libgcc \
        nginx \
        redis \
        sqlite \
        tzdata

COPY --from=chirpstack /usr/bin/chirpstack /usr/bin/chirpstack
COPY --from=gateway-bridge /usr/bin/chirpstack-gateway-bridge /usr/bin/chirpstack-gateway-bridge

# Region and Basic Station files, with their license. Pinned to a commit.
ADD https://github.com/chirpstack/chirpstack-docker.git#91a7826adfc52beb3c0624adeaa8049a4645bd3a /usr/share/chirpstack-docker

COPY ingress.conf /etc/nginx/ingress.conf
COPY --chmod=755 run.sh backup-pre.sh /

# Fail the build early if a binary cannot run on the base image.
RUN chirpstack --version \
    && chirpstack-gateway-bridge version \
    && redis-server --version \
    && redis-cli --version \
    && sqlite3 --version \
    && mkdir -p /tmp/nginx \
    && nginx -t -c /etc/nginx/ingress.conf \
    && test -f /usr/share/chirpstack-docker/configuration/chirpstack/region_eu868.toml

CMD ["/run.sh"]

# The start period is long because the device-profile import runs first.
HEALTHCHECK --start-period=10m --interval=1m --timeout=10s \
    CMD curl -fsS -o /dev/null http://127.0.0.1:8080/ || exit 1

# The build tools add io.hass.arch and io.hass.version.
LABEL \
    io.hass.name="ChirpStack" \
    io.hass.description="ChirpStack v4 LoRaWAN Network Server for Home Assistant" \
    io.hass.type="app" \
    org.opencontainers.image.title="Home Assistant App: ChirpStack" \
    org.opencontainers.image.source="https://github.com/thomasgermain/chirpstack-ha-app" \
    org.opencontainers.image.licenses="MIT"
