#!/usr/bin/env bash
# Usage: next-version.sh [auto|patch|minor|major]
# Print the version of the next release. "auto" (default) follows the biggest
# change of ChirpStack or the Gateway Bridge since the last release: major,
# minor, or else patch. Before the first stable release, use the version in
# config.yaml, or without "-beta.N" if this beta is already released.
set -euo pipefail

bump=${1:-auto}

# Print the major (1) or major.minor (1,2) versions of the ChirpStack images.
upstream() {
    sed -n 's|^FROM chirpstack/[a-z-]*:\([0-9.]*\) .*|\1|p' | cut -d. -f"$1"
}

# Last stable release: a beta has a "-" in its version.
if ! last=$(git describe --tags --abbrev=0 --exclude '*-*' 2>/dev/null); then
    version=$(sed -n 's|^version: "\(.*\)"|\1|p' chirpstack/config.yaml)
    if git rev-parse -q --verify "refs/tags/${version}" > /dev/null; then
        version=${version%%-*}
    fi
    echo "${version}"
    exit 0
fi

if [[ "${bump}" == auto ]]; then
    old=$(git show "${last}:chirpstack/Dockerfile")
    new=$(cat chirpstack/Dockerfile)
    if [[ "$(upstream 1 <<< "${old}")" != "$(upstream 1 <<< "${new}")" ]]; then
        bump=major
    elif [[ "$(upstream 1,2 <<< "${old}")" != "$(upstream 1,2 <<< "${new}")" ]]; then
        bump=minor
    else
        bump="patch"
    fi
fi

IFS=. read -r major minor patch <<< "${last}"
case "${bump}" in
    major) echo "$((major + 1)).0.0" ;;
    minor) echo "${major}.$((minor + 1)).0" ;;
    patch) echo "${major}.${minor}.$((patch + 1))" ;;
    *) echo "Unknown bump: ${bump}" >&2; exit 1 ;;
esac
