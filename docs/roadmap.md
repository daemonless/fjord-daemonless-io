---
title: "fjord Roadmap"
description: "What shipped through fjord 0.6.0 and what comes next: 0.6.1 catalog/spec hygiene and notifications, jobs and portable export in 0.7/0.7.1, networks and resource limits in 0.8, and 1.0."
---

# Roadmap

What shipped through **fjord 0.6.0** and what is planned next, in the order it is likely to land. Nothing here is a promise. Issues and pull requests on [daemonless/fjord](https://github.com/daemonless/fjord) move things up. Full release notes live in the [changelog](https://github.com/daemonless/fjord/blob/main/CHANGELOG.md).

---

## Shipped

### 0.6.0 *(release candidate)*

- **Persistent OS jails &amp; containers (`Create your own`)**: Create long-lived FreeBSD (`base-rcd`, `base-exec`, official FreeBSD OCI &amp; `base.txz` thin/thick jails) and Linux (`debian`, `ubuntu`, `alpine`, `fedora`, `almalinux`, `rockylinux`, `archlinux`) environments from curated base catalogs, with in-place **Packages** (`pkg`, `apt`, `apk`, `dnf`, `pacman`, `zypper`, `xbps`), FreeBSD `rc.d` **Services** management, scheduled package upgrades, and dual rootfs + app-data ZFS restore points.
- **Linux containers on FreeBSD (Linuxulator)**: Opt-in **Allow Linux containers** toggle in Settings with `linuxulator` prerequisite checks, automatic `platform: linux/<arch>` injection, and Linux catalog support on FreeBSD.
- **Declarative GPU passthrough (`hardware.gpu`)**: Engine-agnostic Intel and AMD DRM render-node passthrough (`/dev/dri/renderD*` + `VIDEO_GID`) across FreeBSD Podman, FreeBSD AppJail, and Linux Podman, plus fail-closed `requires` pre-flight gating.
- **Self-HTTPS &amp; step-up password confirmation**: One-click publishing of `fjord` itself over HTTPS through a paired reverse proxy (with a 60-second automatic safety revert and `fjord allow-http` emergency recovery), plus hourly password re-confirmation for container shells, host capability/mount edits, and GPU changes.
- **Persistent shells, Icon Picker &amp; redesigned Cleanup**: Daemon-owned persistent WebSocket shells (survive reloads/tab switches, 256 KiB replay, up to 4 named tabs, bottom/right/fullscreen docking, History audit), browsable catalog/OS/dashboard-icons **Icon Picker** with SVG/PNG upload and monogram fallback, redesigned **System -> Cleanup** checklist cards, BPF ARP pool-IP collision probing, and `format: password` secret generation.

### 0.5.1

- **Interactive `fjord install <app>` TUI &amp; `--plan` parity**: Single-screen 3-level terminal configurator matching the web install wizard, non-TTY fail-fast behavior with `--plan [--json]` and `-y`, plus full install flag parity.
- **New CLI subcommands**: `fjord history`, `fjord checks [--fix]`, `fjord snapshot`, and `fjord validate`.
- **Multi-catalog &amp; AppJail polish**: One-click AppJail Makejails preset, upfront catalog selector, composable catalog dependencies, clean single-engine FreeBSD `rcorder`, and faster batched AppJail status checks.

### 0.5.0

- **Per-app ZFS datasets, restore points &amp; auto-updates**: Automatic child datasets (`zroot/containers/<stack>`), bulk migration, pre-update and daily restore points with **Keep forever** and kept-copy restores, opt-in nightly automatic updates with snapshot rollback, action History with redacted failure excerpts, safe network editing, FreeBSD `netavark` switching, and UFS `vfs` one-click setup.

Earlier releases (`0.3.x` and `0.4.x`) are in the [changelog](https://github.com/daemonless/fjord/blob/main/CHANGELOG.md).

---

## 0.6.1: Catalog standard hardening, notifications &amp; self-update

- **Compose-first catalog metadata &amp; quality gates**: Move daemonless `login` and `web_port` facts out of `fjord-catalog/overrides/daemonless/` into each app's `compose.yaml`, enforce single canonical `/v1/` JSON Schemas across `fjord`, `fjord-catalog`, and docs, verify OCI tag existence before publishing, and ship additive `/v1/` fields (`license`, `service_count`, `health`, `resources`, `web_container_port`, ZFS `workload_profile`) shared across `fjord`, FreeCORE, and Sylve.
- **fjord updates itself**: Nightly self-updates in the maintenance window after stacks, respecting OS package-manager ownership (`pkg`, `apt`, `dnf`), keeping `fjordd.prev`, checking health after restart, and rolling back automatically on a failed start.
- **Notifications &amp; heartbeat**: Optional Apprise-style URLs (`ntfy://`, `gotify://`, `discord://`, `mailto://`, `json://`) with **Send test** (refusing loopback and cloud-metadata targets and muting alerts during active updates), plus an optional heartbeat URL.
- **App notices, catalog updates &amp; recipe merges**: Actionable upgrade notices (`x-daemonless.notices`) that pause auto-update until confirmed, 3-way merge of catalog compose updates onto local edits, and per-app disk usage / optional ZFS `refquota` limits.

## 0.7: Jobs, safe Cancel &amp; crash recovery

- **Unified job queue &amp; safe Cancel**: Serialized per-stack queues so actions on a busy stack wait instead of returning busy errors, an **Activity** tray showing running and queued jobs, and safe **Cancel** for pulls and health watches without interrupting a container swap mid-recreate.
- **Crash recovery**: Write-ahead journal on disk so `fjordd` reconciles interrupted updates or migrations automatically on boot and records them in **History**.

## 0.7.1: Compose history, pre-Apply diff &amp; Portable Export

- **Pre-`Apply` diff &amp; Compose history**: Preview `compose.yaml` and `.env` diffs plus which containers will restart before `Apply` runs, and keep prior deployed configurations and image digests in **History**.
- **Portable stack backup (`fjord export` / `fjord import`)**: Bundle a stack's configuration, `.env`, state, and App Data (excluding external Folder Sets) into a portable archive for off-host backups and host migrations.

## 0.8: Networks, resource limits, startup order &amp; navigation

- **Starts after (`depends_on`)**: Stack startup ordering in Settings with topological boot order, stagger, stop/delete warnings, and cycle checks.
- **Private network isolation &amp; dual-homed routing**: Cross-stack isolation on CNI and `netavark`, preserving LAN default-route priority when a service attaches to both a LAN and private network.
- **Per-service memory &amp; CPU limits**: Optional RAM and CPU caps in **Resources**, compiling to Compose `mem_limit` / `cpus` on Podman and `rctl` rules on AppJail (`kern.racct.enable=1`).
- **Better IPv6 &amp; `Ctrl+K` command palette**: Pinned IPv6 addresses in the wizard and TUI, v6-only stacks, private-network IPv6 ranges, SLAAC / wire probes, and keyboard-first jump navigation.

## 1.0: Production maturity &amp; conformance

- **Simplicity walk (desktop &amp; mobile)**: Review every page and mobile viewport against fjord's "simple first" rules.
- **Auth ceiling completed**: Passkeys (WebAuthn) and `Remote-User` SSO trust behind a configured reverse proxy.
- **Full Compose &amp; engine validation**: Expand `fjord validate` and UI Save/Start checks with live-host and engine capability rules, offering one-click fixes where certain.
- **Release notes &amp; merged logs**: Upstream release notes in **Version...** and time-ordered multi-service logs.
- **Automated compatibility CI**: Full UI, upgrade-path, crash-recovery, and disaster-recovery verification across FreeBSD and Linux.

### 1.0 Release Criteria

| Area | Definition of Done |
| :--- | :--- |
| **Installation &amp; Boot** | Clean install and reboot verified on FreeBSD (Podman + AppJail, Podman-only, ZFS &amp; UFS) and Linux (Fedora `.rpm`, Debian `.deb`). |
| **Upgrades &amp; State** | Sequential upgrades preserve running stacks, migrate `state.json` and `settings.json` automatically, and keep pre-upgrade state backups. |
| **Updates &amp; Recovery** | Failed updates and mid-recreate daemon restarts recover cleanly on boot, leaving the prior known-good container running. |
| **Storage &amp; Backups** | ZFS restore points roll back image and data atomically, and `fjord export` -> `fjord import` restores a stateful stack onto a fresh host. |
| **Networking** | Bridge, host, LAN (DHCP, pool, static), private network isolation, dual-homed routes, and IPv6 pass end-to-end reachability checks. |
| **Security** | Threat model documented; self-HTTPS, step-up shell/mount confirmation, Passkeys, trusted-proxy SSO, and archive path confinement verified. |
| **Specification** | Single canonical `/v1/` JSON Schemas, consumer compatibility matrix (Fjord, FreeCORE, Sylve), and `fjord validate` conformance CLI verified against the catalog. |

## After 1.0

- **Cluster &amp; migration**: Several fjord hosts in one UI; move a stack with its data (`zfs send` incremental cutover) or maintain a warm standby on a peer.
- **Read-only viewers &amp; API tokens**: Optional read-only `viewer` accounts and scoped HTTP API tokens for remote CLI and CI automation.
- **Custom-jail drift guard &amp; catalog export**: Detect ad-hoc edits outside `/config` (`podman diff`) and export custom recipes into shareable catalog repositories.
- Shared services, templates ("New stack from..."), extensions, and cosign image signature verification.

## Ideas, not scheduled

- **VPN networks**: A WireGuard network a stack can join, with a kill switch if the tunnel drops.
- **Kubernetes** as a third engine next to Podman and AppJail: a single FreeBSD node where a stack is a pod, once the node packages land in FreeBSD ports.
- **Btrfs snapshots**: Per-app subvolumes and CoW restore points on Linux hosts running Btrfs.

## Not planned

- **TLS inside `fjordd`**: A reverse proxy in front of it does that better (`0.6` makes pairing and Self-HTTPS one click).
- **Host monitoring dashboards &amp; multi-tab sprawl**: No CPU/RAM/network gauges on the home screen, no 11-tab stack pages, no Prometheus/Loki exporters, and no header notification-bell badge spam.
- **Multiple ZFS child datasets per stack**: One app dataset per stack guarantees atomic single-snapshot rollback across config and database; external media stays in Folder Sets.
- **Enterprise RBAC matrices or hypervisor VM management**: `fjord` stays focused on single-admin container and jail servers, leaving Bhyve VMs and NAS pool administration to [Sylve](https://sylve.io) and [FreeCORE](https://freecore.org).
