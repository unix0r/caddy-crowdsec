# syntax=docker/dockerfile:1
FROM docker.io/library/caddy:2.11.9-builder@sha256:409a9e515de42fb07fda78ac23b0c37f75d6a039858c399cad3de5c1c97eeeeb AS build
# renovate: datasource=go depName=github.com/hslatman/caddy-crowdsec-bouncer
ARG BOUNCER_VERSION=v0.15.2
RUN xcaddy build --with github.com/hslatman/caddy-crowdsec-bouncer/http@${BOUNCER_VERSION}

FROM docker.io/library/caddy:2.11.9@sha256:ba5419d52b77fc3e52d78418342ed27f009d9d36dbae790d12a5dfbbde1b4ab7
# Sicherheitsupdates von Alpine, die neuer sind als das Basis-Image
RUN apk upgrade --no-cache
COPY --from=build /usr/bin/caddy /usr/bin/caddy
