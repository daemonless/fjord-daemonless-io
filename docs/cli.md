---
title: "CLI Reference"
description: "Command-line interface for fjord: interactive install TUI, --plan previews, stack lifecycle, updates, ZFS snapshots, host checks, schema validation, and Self-HTTPS recovery."
---

# Command-Line Interface (`fjord`)

`fjord` ships inside the `fjordd` binary and drives the exact same daemon API as the web UI. Actions stream their live output to your terminal, exit status reflects the checked container or jail outcome (not just an engine exit code), and `--json` emits structured output for scripts and automation.

```sh
# Package installs create the symlink automatically; for manual binary installs:
ln -sf /usr/local/sbin/fjordd /usr/local/sbin/fjord
```

Every subcommand also works when invoked as `fjordd <command>`.

---

## 1. Connecting &amp; Authentication

- **Local host (default)**: By default `fjord` connects over the root-only Unix domain socket at `/var/db/fjord/fjordd.sock` (or `$FJORD_SOCKET`). No password prompt is needed when running as `root` (or via `doas` / `sudo`) on the host.
- **Remote HTTP access**: Set `FJORD_URL` (for example `http://192.168.5.10:3567` or your reverse-proxy HTTPS URL) and `FJORD_SESSION` to a valid session token when driving a remote host.

| Variable | Default | Purpose |
| :--- | :--- | :--- |
| `FJORD_SOCKET` | `/var/db/fjord/fjordd.sock` | Local Unix socket used when `FJORD_URL` is unset. |
| `FJORD_STACKS_DIR` | `/var/db/fjord/stacks` | Stack root (its parent directory sets the default socket location). |
| `FJORD_DATA_DIR` | `/var/db/fjord` | Data directory override (used by offline helpers such as `fjord allow-http`). |
| `FJORD_URL` | *(unset)* | Target HTTP/HTTPS base URL instead of the local Unix socket. |
| `FJORD_SESSION` | *(unset)* | Session cookie value sent with remote `FJORD_URL` requests. |

---

## 2. Installing Applications

Running `fjord install <app>` in an interactive terminal opens a single-screen **3-level TUI configurator** matching the web install wizard (required fields up front, expandable **Options**, expandable **Advanced**, live plan updates, and capability approval).

In scripts, CI, or non-TTY shells, pass `-y` / `--yes` (or `--plan` to preview without deploying); missing required inputs fail fast with the exact flags needed.

```sh
# Open the interactive terminal configurator for Radarr
fjord install radarr

# Preview the resolved install plan (ports, folders, networks, secrets) without deploying
fjord install gitea --choice database=postgres --plan
fjord install gitea --choice database=postgres --plan --json

# Non-interactive install on a dedicated LAN network with HTTPS name and auto-updates
fjord install gitea -y \
  --choice database=postgres \
  --network vlan5 \
  --ip 192.168.5.42 \
  --given-name gitea \
  --auto-update=true

# Install Jellyfin on AppJail with GPU passthrough and a shared media folder
fjord install jellyfin -y \
  --engine appjail \
  --tag pkg-latest \
  --gpu=true \
  --path MOVIES_PATH=/tank/media/movies \
  --set TZ=America/New_York
```

### `fjord install` Flags

| Flag | Description |
| :--- | :--- |
| `--plan` | Preview the resolved install plan without deploying (combine with `--json`). |
| `-y`, `--yes` | Install immediately without opening the TUI and approve requested host capabilities. |
| `--name <name>` | Stack name on disk and in the UI (defaults to the catalog app ID). |
| `--catalog <id>` | Select a specific catalog source when multiple catalogs offer the same app ID. |
| `--engine <podman\|appjail>` | Container runtime engine for this stack. |
| `--app-data <path>` | Override the App Data root directory for this stack. |
| `--tag <tag>` | Image tag or release channel (`latest`, `pkg`, `pkg-latest`). |
| `--choice ID=OPTION` | Select an install-time choice such as `database=postgres` (repeatable). |
| `--set KEY=VAL` | Set a manifest variable value (repeatable). |
| `--path KEY=DIR` | Set host folder(s) for a path variable (repeatable). |
| `--network <net>` | Attach the primary service to a named LAN network, `bridge`, `host`, or `none`. |
| `--ip <ipv4>` | Pin a specific IPv4 address or CIDR on `--network`. |
| `--ip6 <ipv6>` | Pin a specific IPv6 address on `--network`. |
| `--mac <mac>` | Pin a specific MAC address on `--network`. |
| `--service-net SVC=NET[:IP]` | Override networking for a specific service in a multi-service stack (repeatable). |
| `--given-name <label\|none>` | Register `<label>.<domain>` with your [names provider](networking.md#names-and-local-https), or `none` to skip naming. |
| `--restart POLICY[:RETRIES]` | Set restart policy (`unless-stopped`, `always`, `on-failure[:N]`, `no`). |
| `--auto-update[=BOOL]` | Enable or disable nightly automatic updates for this stack. |
| `--gpu[=BOOL]` | Enable or disable host GPU render-node passthrough when supported. |
| `--fresh-data` | Set aside leftover kept data instead of reusing it. |
| `--no-start` | Create and provision the stack on disk without starting containers. |
| `--allow-capabilities` | Approve requested host capabilities in non-TTY mode without `-y`. |
| `--json` | Emit structured JSON output (with `--plan`). |

---

## 3. Stack Lifecycle &amp; Inspection

Flags and positional arguments can appear in either order (`fjord status radarr --json` or `fjord status --json radarr`).

```sh
# List all stacks, engine, state, and address
fjord ls
fjord ls --json

# Detailed service and container status for one stack
fjord status immich
fjord status immich --json

# Start, stop, or restart a stack
fjord up radarr
fjord down radarr
fjord restart radarr

# Stream container logs (all services or specific services)
fjord logs -f --tail 100 immich
fjord logs -f immich server

# Open an interactive terminal inside a running container or jail
fjord exec radarr
fjord exec immich database
```

---

## 4. Updates, Rollback &amp; ZFS Snapshots

Updates run inside `fjordd` with the same 30-second stay-up check and rollback recording as the web UI (see [Updates](updates.md)):

```sh
# Update one stack (all services, or only named services)
fjord update radarr
fjord update immich server machine-learning

# Update every stack that currently has an available image update, one at a time
fjord update --all

# Roll back to the previous recorded image (all services or specific services)
fjord rollback radarr
fjord rollback immich server

# List, save, or restore ZFS restore points for a stack
fjord snapshot radarr list
fjord snapshot radarr save --note "before major upgrade" --keep-forever
fjord snapshot radarr restore <snapshot-name> --yes
```

---

## 5. History, Host Checks, Validation &amp; Recovery

```sh
# Show fleet-wide or per-stack action history and redacted failure excerpts
fjord history --limit 20
fjord history radarr --json

# Audit host readiness checks or apply a one-click fix
fjord checks
fjord checks --json
fjord checks --fix cni-epair

# Validate an x-fjord manifest or catalog.json offline against the JSON Schema
fjord validate manifests/radarr.yaml
fjord validate catalog.json --json

# Emergency recovery: re-enable plain HTTP if Self-HTTPS proxy access is broken
fjord allow-http
```

---

## 6. Removal, Catalogs, Pruning &amp; Account Management

```sh
# Stop and remove a stack (keeps App Data on disk by default)
fjord delete radarr

# Non-interactive removal including the stack's App Data folders/dataset
fjord delete --purge-data --yes radarr

# Refresh all configured App Store catalogs immediately
fjord catalog refresh

# Reclaim unused containers, networks, build leftovers, and dangling images
fjord prune
fjord prune --all-images --volumes --engine podman

# Create or reset the web UI sign-in account (signs out existing browser sessions)
fjordd passwd
fjordd passwd --user admin
printf '%s\n' "$NEW_PASSWORD" | fjordd passwd --user admin --password-stdin
```

---

## 7. Command Summary

| Command | Summary |
| :--- | :--- |
| `fjord ls [--json]` | List stacks and their runtime status. |
| `fjord status <stack> [--json]` | Show detailed stack, service, and container status. |
| `fjord up <stack>` | Bring a stack up. |
| `fjord down <stack>` | Stop and tear down a stack. |
| `fjord restart <stack>` | Restart a stack in place. |
| `fjord update <stack\|--all> [svc...]` | Pull and recreate a stack (or every stack with updates). |
| `fjord logs [-f] [--tail N] <stack> [svc...]` | Stream container or jail logs. |
| `fjord rollback <stack> [svc...]` | Roll back services to their previous image. |
| `fjord delete [--purge-data] [--yes] <stack>` | Stop and remove a stack (optionally deleting App Data). |
| `fjord install <app> [flags]` | Install an app interactively (TUI), with `--plan`, or non-interactively (`-y`). |
| `fjord history [<stack>] [--limit N] [--json]` | Show fleet or stack action history and failure excerpts. |
| `fjord checks [--fix <id>] [--json]` | Show host readiness checks or apply a supported fix. |
| `fjord snapshot <stack> [subcommand] [flags]` | List, save, or restore ZFS restore points. |
| `fjord validate <file> [--json]` | Validate an `x-fjord` manifest or `catalog.json` offline. |
| `fjord catalog refresh` | Re-fetch all configured catalogs. |
| `fjord prune [--engine E] [--all-images] [--volumes]` | Reclaim unused container, image, network, and volume disk space. |
| `fjord exec <stack> [svc]` | Open an interactive shell inside a running service. |
| `fjord allow-http [--data-dir DIR] [--stacks-dir DIR]` | Turn off Require HTTPS to allow plain HTTP again. |
| `fjordd passwd [--user NAME] [--password-stdin]` | Set or reset the web UI user name and password. |
