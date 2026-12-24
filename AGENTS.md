# Guide for AI agents

This repository packages [ChirpStack](https://www.chirpstack.io) v4 (LoRaWAN
Network Server) as a Home Assistant app (formerly "add-on"). It is a Home
Assistant app repository with one app, in `chirpstack/`.

## Rules

- Write everything in simple international English: code, comments,
  documentation, commit messages, pull requests. The only exception is
  `chirpstack/translations/fr.yaml`, the French texts of the options.
- When you change an option or a port, update both `en.yaml` and `fr.yaml`.
- Keep it simple. Add an option, a script or a dependency only when it is
  really needed. Prefer to remove code.
- Do not edit `version` in `chirpstack/config.yaml`: the Release workflow sets it
  (only exception: a beta, see "Release").
- Never change the `slug`, or move files out of `/data`, without a migration:
  users would lose their data.
- Never log or commit secrets (MQTT password, API secret).

## Structure

| Path | Content |
| --- | --- |
| `chirpstack/config.yaml` | App definition: options, ports, backup, image |
| `chirpstack/Dockerfile` | The image. Contains all upstream versions |
| `chirpstack/DOCS.md` | User documentation, shown in Home Assistant |
| `chirpstack/CHANGELOG.md` | Shown in Home Assistant when an update is available |
| `chirpstack/translations/` | Names and descriptions of the options and ports (English and French) |
| `chirpstack/run.sh` | Starts the app, see below |
| `chirpstack/backup-pre.sh` | Copies the database before a backup |
| `chirpstack/ingress.conf` | nginx proxy that makes the web UI work with ingress |
| `.github/workflows/` | `lint`, `builder` (test build, or publish) and `release` |
| `.github/scripts/` | Version and changelog scripts used by `release` |
| `renovate.json` | Automatic update pull requests |

## How the app starts

The official images only contain one program each, and a Home Assistant app is one
container. So `run.sh` runs everything, in this order:

1. restores the database after a backup restore;
2. writes the configuration files in `/etc/chirpstack*` from the app options, the
   MQTT service of the Supervisor and the upstream region files;
3. starts Redis;
4. downloads and imports the device-profile catalog (an error is only a warning);
5. starts ChirpStack (port 8080), nginx (port 8099, only for ingress) and the
   Gateway Bridges (UDP 1700 and port 3001).

If one program stops, `run.sh` stops the app.

## Data and backups

- `/data`: SQLite database, Redis data and the generated API secret. Always
  included in the Home Assistant backup.
- `/config` (`app_config`): only the files of the `custom_config` option. Also
  included in the backup.
- Backups are *hot*: the app keeps running. A plain copy of a database in use can
  be broken, so `backup-pre.sh` makes a clean copy, `/data/backup.sqlite`.
  `backup_post` deletes it.
- After a restore, `run.sh` replaces the database with this copy. It
  detects a restore because `/data/.live` is missing: this file is excluded from
  the backups.
- Do not add the main database to `backup_exclude`. When the app is stopped, the
  Supervisor does not run `backup_pre`, so the backup would have no database.
- SQLite uses WAL mode, so that the copy does not block ChirpStack.

## Versions

- The app has its own version, `major.minor.patch`. It does not follow the
  ChirpStack version.
- `next-version.sh` compares the ChirpStack and Gateway Bridge tags in the
  Dockerfile with the last release:
  - major change of one of them: major;
  - minor change of one of them: minor;
  - anything else (upstream patch, app fix, base image): patch.
- For a new feature of the app, choose `minor` in the Release workflow.
- The upstream versions are only in the `FROM` lines of the Dockerfile.

## Update ChirpStack

Renovate opens a pull request that changes the `FROM` line. To do it by hand,
change the tag of `chirpstack/chirpstack-sqlite` in `chirpstack/Dockerfile`.

Before the merge:

1. Read the ChirpStack changelog for changes in the configuration or the
   database.
2. Check that the CI is green. The build runs each binary once.
3. For a minor version, test the web UI in the sidebar. `ingress.conf` rewrites
   URLs in the UI files, so a change in the UI can break it. Port 8080 (closed
   by default) does not use this proxy.

The Gateway Bridge, the base image and the GitHub Actions are updated in the
same way.

Renovate also proposes major versions, in a separate pull request. Do not merge
one before you read the migration guide and test the update and a restore.

### Update the region files

This is rarely needed: only when upstream adds or fixes a region.

1. In the Dockerfile, change the commit of `chirpstack-docker` in the `ADD` line.
2. For a new region, add its id to `region` in the schema of `config.yaml`.
3. Check that `set_mqtt` in `run.sh` still replaces the MQTT server, username and
   password.

## Release

Run **Actions → Release → Run workflow** on `main`, or `gh workflow run release.yaml`.
Keep `bump` on `auto` for normal releases.
The workflow:

1. computes the version;
2. builds, signs and publishes the images to
   `ghcr.io/thomasgermain/chirpstack-ha-app`;
3. updates `config.yaml` and `CHANGELOG.md`, commits, tags, and creates the
   GitHub release.

The changelog is made from the commit titles since the last tag, so write clear
titles. To write it by hand, add a `## <version>` section to `CHANGELOG.md`
before the release: the workflow keeps it.

If the workflow fails before step 3, nothing changed for the users: run it again.
Release soon after merging a change in `config.yaml`, because Home Assistant
reads this file directly from `main`.

### Beta before the first stable release

The first version is a beta, `1.0.0-beta.1`. The next release is `1.0.0`. For
another beta, first change `version` in `config.yaml` by hand to `1.0.0-beta.2`.
Do not make betas after `1.0.0`: Home Assistant would offer them to all users.

### First setup on GitHub

Only once, for a new repository:

1. Install the [Renovate GitHub app](https://github.com/apps/renovate) on the
   repository.
2. Allow GitHub Actions to push to `main`, if the branch is protected.
3. Run the first release, then make the `chirpstack-ha-app` package public
   (package page → *Package settings* → *Change visibility*). Before this,
   Home Assistant cannot install the app.

## Test locally

```bash
docker build -t local/chirpstack chirpstack
bash .github/scripts/next-version.sh
```

The app needs the Supervisor to start (options and MQTT service). To test it,
copy `chirpstack/` to the local apps folder of a Home Assistant installation and
remove the `image:` line from the copy, so that Home Assistant builds it.
