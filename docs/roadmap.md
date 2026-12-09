---
title: "fjord Roadmap"
description: "What shipped in fjord 0.5.0 and what comes next: 0.5.1 CLI/TUI parity and schema validation, custom jails and self-HTTPS in 0.6, unattended updates and notifications in 0.6.1, jobs and portable export in 0.7/0.7.1, networks in 0.8, and 1.0."
---

# Roadmap

What shipped in **fjord 0.5.0** and what is planned next, in the order it is likely to land. Nothing here is a promise. Issues and pull requests on [daemonless/fjord](https://github.com/daemonless/fjord) move things up. Full release notes live in the [changelog](https://github.com/daemonless/fjord/blob/main/CHANGELOG.md).

---

## Shipped

### 0.5.0

- **Per-app ZFS datasets &amp; migration**: New installs on ZFS get their own child dataset (`zroot/containers/<stack>`); existing plain-folder apps migrate one at a time or in bulk from **Settings → Storage**.
- **ZFS restore points &amp; kept copies**: Pre-update snapshots, manual snapshots with notes, **Keep forever** toggles, scheduled daily restore points with age retention, one-click restore (**App only** or **App and data**), and kept-data detection on reinstall.
- **Automatic updates with snapshot rollback**: Opt-in per stack or in bulk, with update levels (*Notify* through *Rebuilds*, *Patch*, *Minor*, and *All*) in a configurable maintenance window, taking a pre-update ZFS restore point and rolling back automatically if the health watch fails.
- **Action history &amp; tabbed System page**: Per-stack **History** tab and global **System → History** with bounded, secret-redacted failure log excerpts, counted unattended failure notices, unified **Jobs** banner for bulk runs, and instant-loading **Checks / Cleanup / History** tabs.
- **Safe network editing &amp; FreeBSD `netavark` switching**: In-place safe edits on CNI conflists, idle full edits on CNI and `netavark`, pinned-IP validation, expandable attached-apps lists, boot DHCP retries, and two-way FreeBSD `netavark` switching from **System**.
- **FreeBSD UFS `vfs` fix, preferences &amp; secrets**: One-click `vfs` driver setup on UFS hosts, `format: base64` secret generation, date/time format and IANA timezone preferences, Open-first stack headers, and updated French translations.

Earlier releases (`0.3.x` and `0.4.x` covering Linux support, built-in sign-in, HTTPS names, the `fjord` CLI, **Update all** with SBOM diffs, and AppJail parity) are in the [changelog](https://github.com/daemonless/fjord/blob/main/CHANGELOG.md).

## 0.5.1: CLI/TUI parity, validation &amp; polish

- **Interactive `fjord install <app>` configurator**: Single-screen 3-level terminal form matching the web install wizard (up front, expandable **Options**, expandable **Advanced**, live plan updates, and capability approval) when run in an interactive TTY.
- **Agent &amp; script `--plan` parity**: Non-TTY or `-y` / `--yes` runs never prompt, fail fast with exact required flags, and support `fjord install <app> --plan [--json]` plus full install flag parity (`--path`, `--service-net`, `--restart`, `--auto-update`, `--fresh-data`, `--allow-capabilities`).
- **New CLI subcommands &amp; schema validator**: `fjord history` for host-wide or per-stack History and failure excerpts, `fjord checks` for **System → Checks** and one-click fixes, `fjord snapshot` for managing ZFS restore points, and `fjord validate <file>` for offline JSON Schema validation of `x-fjord` manifests and catalogs.
- **Multi-catalog polish &amp; composable catalog stacks**: 1-click [AppJail Makejails](https://github.com/AppJail-makejails/central/blob/main/fjord.md) catalog preset on FreeBSD, catalog URL validation before saving, non-blocking background icon refreshes, upfront catalog selector when multiple catalogs offer the same app, and composable catalog service dependencies (`depends` and `choices` app references) that fold single-service recipes into private-network stacks.
- **Packaging, AppJail &amp; performance polish**: Clean FreeBSD `rcorder` boot ordering on single-engine hosts (Podman without AppJail or vice versa), live `<net>.appjail` DNS resolution checks and `AppJail.setup` config detection, quiet `adopt` probes when Podman is disabled, inline Linux `netavark-dhcp-proxy` guidance when configuring LAN networks, batched AppJail status checks, and lighter read-only interface lookups.

## 0.6: Jails you build yourself, self-HTTPS &amp; step-up safety

- **Jails &amp; containers you build yourself**: Write or generate a `Containerfile` (Podman via Compose `build:`) or `Makejail` (AppJail) for apps not in any catalog. A guided **Build a jail / container** form defaults on FreeBSD to `base-rcd` (`rcd(8)` supervising either FreeBSD port `rc.d` services or `.ucl` units, with `base-exec` and Linux starters alongside it), keeps `/config` in its own ZFS dataset, diffs installed packages across rebuilds, watches health for 30 seconds, and rolls back `:previous` images and ZFS restore points on failure.
- **One-click HTTPS for fjord &amp; step-up confirmation**: Publish `https://fjord.<domain>` through a linked reverse proxy from **Settings** (verifying HTTPS reachability before offering proxy-only HTTP access, while keeping TLS out of `fjordd`), require password re-confirmation before opening an in-browser shell, adding new host mounts, or building custom recipes, and log shell sessions in **History**.

## 0.6.1: Unattended &amp; informed

- **fjord updates itself**: Nightly self-updates in the same maintenance window after stacks, respecting OS package-manager ownership (`pkg`, `apt`, `dnf`), keeping `fjordd.prev`, backing up state on version changes, checking health after restart, and rolling back automatically on a failed start.
- **Notifications &amp; heartbeat**: Optional Apprise-style URLs (`ntfy://`, `gotify://`, `discord://`, `mailto://`, `json://`) with **Send test** (refusing loopback and cloud-metadata targets and muting alerts during active updates), plus an optional heartbeat URL.
- **App notices, catalog updates &amp; screenshots**: Actionable upgrade notices (`x-daemonless.notices`) that pause auto-update until confirmed, a **New** badge for recent catalog entries, catalog news lines, optional app screenshots in store previews, and a "new major is out" note in the Update panel.
- **Recipe changes, reviewed**: 3-way merge of catalog compose changes onto local edits, applied silently when clean and surfaced for review on conflict.
- **Disk usage, quotas &amp; App data migration**: Per-app disk usage and optional ZFS `refquota` limits on stack pages, low-disk-space pre-flight warnings before pulls or snapshots, and a guided flow to move an `App data` root off `/` onto a dedicated ZFS dataset.

## 0.7: Jobs, safe Cancel &amp; crash recovery

- **Unified job queue &amp; safe Cancel**: Delete, install, update, apply, start/stop, migrations, and prune run through serialized per-stack queues so actions on a busy stack wait instead of returning busy errors. An **Activity** tray shows running and queued jobs; **Cancel** aborts pulls or health watches cleanly without ever interrupting a container swap mid-recreate.
- **Crash recovery**: In-flight stack changes record a write-ahead journal on disk so `fjordd` reconciles interrupted updates or migrations automatically on boot and records them in **History**.
- **Clean up leftovers**: Find and remove unused buildah containers, orphaned AppJail jails, unclaimed epairs/bridges, stale CNI reservations, and deleted-stack PF anchors.

## 0.7.1: Compose history, pre-Apply diff &amp; Portable Export

- **Pre-`Apply` diff &amp; Compose history**: Preview the `compose.yaml` and `.env` diff plus which containers will restart before `Apply` runs, and keep every successful deploy's configuration and image digests in **History** to diff or redeploy later.
- **Portable stack backup (`fjord export` / `fjord import`)**: Bundle a stack's configuration, `.env`, state, and App Data (excluding external Folder Sets) into a portable archive for off-host backups and moving stacks to a new host.

## 0.8: Networks, resource limits, startup order &amp; navigation

- **Starts after (`depends_on`)**: Stack startup ordering in Settings with topological boot order, stagger, stop/delete warnings, and cycle checks.
- **Private network isolation &amp; dual-homed routing**: Enforce cross-stack isolation between private networks on both CNI and `netavark`, and preserve LAN default-route priority when a service attaches to both a LAN network and a private stack network.
- **Per-service memory &amp; CPU limits**: Optional RAM and CPU caps in **Resources**, compiling down to Compose `mem_limit` / `cpus` on Podman and `rctl` rules on AppJail (when `kern.racct.enable=1` is enabled on the host).
- **Better IPv6**: Pinned IPv6 addresses in the install wizard and TUI, preserving v6 on Adopt, Open links and published ports over IPv6, v6-only stacks, private-network IPv6 ranges, and SLAAC / wire probes.
- **`Ctrl+K` command palette**: Jump to any stack, app, or page and trigger Update, Logs, or Shell from the keyboard.

## 1.0: Production maturity &amp; conformance

- **Simplicity walk (desktop &amp; mobile)**: Review every page and mobile viewport against fjord's "simple first" rules, verified with an outside home-user walkthrough before tagging.
- **Auth ceiling completed**: Passkeys (WebAuthn) and `Remote-User` SSO trust behind a configured reverse proxy, completing single-administrator authentication hardening.
- **Full Compose &amp; engine validation (`fjord validate` + fixes)**: Expand `fjord validate` and UI Save/Start checks with live-host and engine capability rules (LAN address in use, .NET without `allow.mlock`, host network on AppJail, `:latest` with auto-update, subnet mismatches), offering one-click fixes where certain.
- **Release notes &amp; merged logs**: Upstream release notes in **Version…** and multi-service logs merged in time order with "since" presets.
- **Docs &amp; automated compatibility CI**: Complete setup, security, networking, AppJail, and Bastille/iocage migration guides, backed by automated UI, upgrade-path, crash-recovery, and disaster-recovery test suites.

### 1.0 Release Criteria

| Area | Definition of Done |
| :--- | :--- |
| **Installation &amp; Boot** | Clean install and reboot verified on FreeBSD (Podman + AppJail, Podman-only, ZFS &amp; UFS) and Linux (Fedora `.rpm`, Debian `.deb`). |
| **Upgrades &amp; State** | Sequential upgrades preserve running stacks, migrate `state.json` and `settings.json` automatically, and keep pre-upgrade state backups. |
| **Updates &amp; Recovery** | Failed updates and mid-recreate daemon restarts recover cleanly on boot, leaving the prior known-good container running. |
| **Storage &amp; Backups** | ZFS restore points roll back image and data atomically, and `fjord export` → `fjord import` restores a stateful stack onto a fresh host. |
| **Networking** | Bridge, host, LAN (DHCP, pool, static), private network isolation, dual-homed routes, and IPv6 pass end-to-end reachability checks. |
| **Security** | Threat model documented; self-HTTPS, step-up shell/mount confirmation, Passkeys, trusted-proxy SSO, and archive path confinement verified. |
| **Specification** | Public JSON Schemas, per-engine capability matrix, and `fjord validate` conformance CLI published and verified against the catalog. |

## After 1.0

- **Cluster &amp; migration**: Several fjord hosts in one UI; move a stack with its data (`zfs send` incremental cutover) or maintain a warm standby on a peer.
- **Read-only viewers &amp; API tokens**: Optional read-only `viewer` accounts and scoped HTTP API tokens for remote CLI and CI automation.
- **Custom-jail drift guard &amp; catalog export**: Detect ad-hoc edits outside `/config` (`podman diff`) and export custom recipes into shareable catalog repositories.
- Shared services, templates ("New stack from…"), extensions, persistent shells, and cosign image signature verification.

## Ideas, not scheduled

- **VPN networks**: A WireGuard network a stack can join, with a kill switch if the tunnel drops.
- **Kubernetes** as a third engine next to Podman and AppJail: a single FreeBSD node where a stack is a pod, once the node packages land in FreeBSD ports.
- **Btrfs snapshots**: Per-app subvolumes and CoW restore points on Linux hosts running Btrfs.

## Not planned

- **TLS inside `fjordd`**: A reverse proxy in front of it does that better (`0.6` makes pairing one click).
- **Host monitoring dashboards &amp; multi-tab sprawl**: No CPU/RAM/network gauges on the home screen, no 11-tab stack pages, no Prometheus/Loki exporters, and no header notification-bell badge spam.
- **Multiple ZFS child datasets per stack**: One dataset per stack guarantees atomic single-snapshot rollback across config and database; external media stays in Folder Sets.
- **Enterprise RBAC matrices or pet-jail management**: `fjord` manages declarative Compose and AppJail stacks for single-admin servers, leaving imperative `bastille`/`iocage` rootfs trees and VM fleets to tools built for them.
