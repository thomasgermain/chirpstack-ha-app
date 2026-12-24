#!/usr/bin/env bash
# Usage: prepare-release.sh <version>
# Set the version in config.yaml, add a CHANGELOG.md section made from the
# commits since the last tag and the upstream versions, and print the text of
# this section.
# A section that already exists for this version (written by hand) is kept.
set -euo pipefail

version=$1
changelog=chirpstack/CHANGELOG.md

sed -i "s|^version: .*|version: \"${version}\"|" chirpstack/config.yaml

if ! grep -qxF "## ${version}" "${changelog}"; then
    last_tag=$(git describe --tags --abbrev=0)
    {
        printf '# Changelog\n\n## %s\n\n' "${version}"
        git log --no-merges --format='- %s' "${last_tag}..HEAD"
        sed -n \
            -e 's|^FROM chirpstack/chirpstack-sqlite:\([0-9.]*\) .*|- Contains ChirpStack \1.|p' \
            -e 's|^FROM chirpstack/chirpstack-gateway-bridge:\([0-9.]*\) .*|- Contains ChirpStack Gateway Bridge \1.|p' \
            chirpstack/Dockerfile
        tail -n +2 "${changelog}"
    } > "${changelog}.new"
    mv "${changelog}.new" "${changelog}"
fi

awk -v title="## ${version}" '/^## /{show = ($0 == title); next} show' "${changelog}"
