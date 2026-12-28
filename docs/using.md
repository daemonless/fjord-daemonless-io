---
title: "Operating Guide"
description: "Administrator guide for operating fjord: deploying catalog apps, creating persistent OS jails and containers, Linuxulator on FreeBSD, GPU passthrough, lifecycle management, storage, cleanup, and settings."
---

# Operating Guide

`fjord` organizes container and jail operations across **Store**, **Stacks**, **Networks**, **Volumes**, **System**, and **Settings**, alongside **Create your own** and the built-in [`fjord` CLI](cli.md).

---

## 1. Deploying Apps via the Store

![The fjord App Store](img/store-dark.png#only-dark)
![The fjord App Store](img/store-light.png#only-light)

The **Store** lists applications and multi-service stacks across your enabled [catalogs](catalogs.md), with **Cards** and **List** views and component-aware search (searching for a stack part such as `immich-server` surfaces its parent stack).

### OS, Architecture &amp; Linux Containers on FreeBSD
- Applications incompatible with your host OS or CPU architecture (`amd64` vs. `arm64`) are filtered automatically; a counter lets you inspect hidden entries.
- **Linux containers on FreeBSD**: Enable **Allow Linux containers** under **Settings -> General** to unlock Linux catalogs (such as **LinuxServer**) on FreeBSD hosts with Linuxulator enabled. Linux-compat apps display a Linuxulator badge, check the `linuxulator` prerequisite before install, and inject `platform: linux/<arch>` automatically.

### The Install Wizard
Selecting an app opens a three-level install wizard (**Required**, **Options**, and **Advanced**):

- **Typed Settings &amp; Secrets**: Prompts render as switches (`bool`), bounded numbers (`int`), dropdowns (`choice`), storage sizes (`size`), public URLs (`public_url`), or generated secrets (created automatically at install unless you enter your own).
- **Install Choices**: Multi-database or modular stacks offer pickers (for example `SQLite`, `PostgreSQL`, `MariaDB`, or `External`) that update services, variables, and AppJail templates automatically.
- **Storage &amp; Folder Sets**: Map shared media or download libraries in one click via **Add folder set...** (`Media`, `Downloads`, `Photos`), or browse host paths directly. Stateless apps are labeled **No app data**.
- **Per-Service Networking &amp; Names**: Multi-service stacks place the web frontend on your default or LAN network and isolate databases/caches on a private network. When paired with a [names provider](networking.md#names-and-local-https), toggle **Open it at `https://<app>.apps.lan`** right in the wizard.
- **GPU Acceleration**: Apps declaring `hardware.gpu` show an optional or required GPU toggle when a compatible render node (`/dev/dri/renderD*`) is available. See [GPU Acceleration](guides/gpu.md).
- **Release Channel &amp; Engine**: Pick `latest`, `pkg`, or `pkg-latest`, and choose `podman` or `appjail` (on FreeBSD).
- **Capability Review**: Before installing, the wizard highlights elevated host capabilities requested by a manifest (`privileged`, `cap_add`, `devices`, host namespaces, jail annotations, or bind mounts outside App Data and Folder Sets).

Before writing anything, `fjordd` runs **pre-flight checks** (`min_catalog_version`, `requires`, ports, addresses, architecture); if a default port is already held, the wizard picks a free port and names what holds the default.

---

## 2. Persistent OS Jails &amp; Containers (`Create your own`)

Beyond catalog apps, `fjord` lets you create and operate long-lived OS jails and containers from **Create your own** in the sidebar:

- **Unified creation**: Pick **Jail** (on FreeBSD) or **Container**, choose a base image from the **FreeBSD Bases** (`base-rcd`, `base-exec`, official FreeBSD `base.txz` thin or thick jails on AppJail) or **Linux Bases** (`debian`, `ubuntu`, `alpine`, `fedora`, `almalinux`, `rockylinux`, `archlinux`) catalogs, configure networking and mounts, and optionally toggle **Start after creating**.
- **Resources tab**: Inspect and edit mounts, ports, and the jail's persistent rootfs ZFS dataset (including live persistent vs. total usage).
- **Packages tab**: Search, install, remove, and upgrade OS packages in place (`pkg`, `apt`, `apk`, `dnf`, `pacman`, `zypper`, or `xbps`) with confirmation prompts and optional scheduled package upgrades.
- **Services tab**: View, enable, disable, start, stop, and restart `rc.d` daemons inside FreeBSD jails.
- **Restore points**: ZFS-backed persistent jails support rootfs plus companion app-data restore points and one-click rollback just like catalog stacks.

---

## 3. Adopting Existing Containers &amp; Jails

**Adopt** on the Stacks overview (and during initial Setup) lists unmanaged Podman containers, external `podman-compose` projects, and AppJail jails running on the host. `fjord` reconstructs a standard `compose.yaml` (or AppJail director bundle) from the live runtime configuration and replaces it in place, keeping its image, mounts, network address, MAC, and name without moving data.

---

## 4. Stack Lifecycle, Icons, Health &amp; Persistent Shells

![The stacks overview: every stack, its state, its update and where it answers](img/stacks-dark.png#only-dark)
![The stacks overview: every stack, its state, its update and where it answers](img/stacks-light.png#only-light)

![A stack page, Services tab](img/stack-dark.png#only-dark)
![A stack page, Services tab](img/stack-light.png#only-light)

The **Stacks** page supports **Cards** and **List** views, displaying each stack's engine, health status, address or HTTPS name, and pending updates (including **Update all**).

### Lifecycle &amp; Access Actions
- **Open (`▾` menu) &amp; Sign in**: Opens the web interface by its HTTPS name or direct IP:port, and manages names on your [names provider](networking.md#names-and-local-https). If the app declares initial or generated credentials, **Sign in** beside **Open** lets you copy them.
- **Custom Icons**: Click a stack's icon to open the browsable **Icon Picker** (catalog icons, OS icons, searchable dashboard-icons library, or custom SVG/PNG upload with sanitization). Stacks without an icon display a clean two-letter monogram.
- **Start / Stop / Restart**: Runs inside `fjordd` and verifies the resulting container or jail state.
- **Update / Roll back / Change Version...**: Reviews SBOM package diffs, watches updated containers stay healthy, pins digests, or rolls back to the previous image (and ZFS restore point when available). See [Updates](updates.md).
- **History &amp; Restore Points**: Each stack's **History** tab records every install, start, update, shell session, restore, and failure (with bounded, secret-redacted log excerpts). On ZFS-backed stacks, it also manages restore points: **Save restore point** with an optional note, **Keep forever** to exempt a snapshot from pruning, and one-click restore (**App only** or **App and data**).

![Per-stack ZFS restore points and durable action history](img/restore-points-dark.png#only-dark)
![Per-stack ZFS restore points and durable action history](img/restore-points-light.png#only-light)

- **Delete &amp; Kept Data**: Stops and removes the stack while keeping App Data on disk by default, with an explicit purge option once confirmed stopped. Reinstalling an app whose data was kept detects the existing folder or ZFS dataset and offers to reuse it or set it aside cleanly.
- **Jobs Banner**: Bulk actions such as **Update all** and bulk ZFS dataset migrations report live progress in a unified top banner while preserving your active tab across stacks.

### Background Health Watch &amp; Recovery Policy
`fjordd` continuously monitors every running stack in the background, checking restart counts, non-zero exit codes, container healthchecks, and empty AppJail jails (ignoring clean one-shot init containers). Under each stack's **Settings** tab you can configure:

- **Restart policy**: Boot and crash behavior (`always`, `unless-stopped`, `on-failure`, `no`).
- **Recovery policy**: What `fjordd` does when a service enters a failure loop (**do nothing**, **restart**, or **stop**), bounded by a maximum attempt count and cooldown window.

### Interactive Diagnostics Drawer &amp; Persistent Shells
The bottom drawer on every stack page (dockable to **bottom**, **right**, or **fullscreen**) provides three live views:

1. **Output**: Durable record of engine runs (`podman-compose`, `appjail-director`), post-update health watches, and name registrations.
2. **Logs**: Real-time ANSI-color log streaming from the Libpod socket or jail log.
3. **Shell**: Daemon-owned persistent WebSocket terminal sessions inside the running container or jail. Sessions survive browser reloads and tab switches with 256 KiB of scrollback replay, support up to 4 named shell tabs per container, and record open/close audit events in History.

---

## 5. Direct Specification Editing

`fjord` treats the files on disk in `/var/db/fjord/stacks/<stack>/` as the ground truth:

- **compose.yaml / Makejail**: Built-in CodeMirror editor with YAML anchor and merge-key awareness. Switching away with unsaved edits prompts before discarding.
- **.env &amp; Resources**: Structured editors for variables, ports, GPU toggles, and mounts (including SELinux `:z` and mount options on Linux).

Clicking **Save** writes to disk without disrupting running containers; clicking **Save &amp; Apply** recreates only the services affected by your edits and runs a stay-up health check.

---

## 6. Volumes, ZFS Datasets &amp; Storage

- **Per-App ZFS Datasets**: On hosts where **App data** lives on ZFS, each new install automatically gets its own child dataset (`zroot/containers/<stack>`) so restore points, rollbacks, and deletes stay scoped to that app. Existing plain-folder apps can be moved onto their own dataset one at a time (with downtime and free-space estimates) or in bulk from **Settings -> Storage**.
- **Local Volumes**: Named volumes managed by Podman on the **Volumes** page.
- **Remote Volumes**: `nfs://server/export` (FreeBSD and Linux) and `smb://user@server/share` (Linux hosts) mounted as named container volumes.
- **Safety**: Volumes referenced by an installed stack cannot be deleted accidentally.

---

## 7. Host Conditions &amp; System Diagnostics

![System diagnostics: Checks, Cleanup, and History tabs](img/system-dark.png#only-dark)
![System diagnostics: Checks, Cleanup, and History tabs](img/system-light.png#only-light)

- **Conditions Banner**: Background host and engine checks run on a timer and whenever runtime state changes. Problems (a stopped Podman socket, missing PF anchor, outdated `cni-epair` plugin, FreeBSD UFS `vfs` storage mismatch, or unreachable names provider) appear in a top banner across every page, can be muted when non-critical, and re-verify automatically before clearing.
- **System Tabs (`Checks`, `Cleanup`, `History`)**: Three deep-linkable tabs (`#/system/checks`, `#/system/cleanup`, `#/system/history`):
    - **Checks**: Runs readiness checks concurrently and configures `cni-epair`, `cni-dnsname`, PF anchors, FreeBSD UFS `vfs` storage, Podman CNI/netavark switching, `linuxulator`, `gpu-dri`, and `dnsmasq` on FreeBSD, or verifies `podman.socket`, `firewalld`/`ufw`, and SELinux on Linux.
    - **Cleanup**: Unified checklist cards with reclaimable item and byte previews, a segmented `Podman` / `AppJail` engine switcher, safe pruning of unused images, stopped containers, orphaned private networks, and build leftovers (protecting active AppJail roots and mounts), plus a **Leftover App Data** list with **Install again** or permanent removal.
    - **History**: Chronological action history across all stacks, including counted unattended failure notices and redacted error excerpts.

---

## 8. Settings

`Settings` is organized across seven tabs:

- **General**: Default engine (`podman` or `appjail`), **Allow Linux containers** (on FreeBSD), date/time formatting (ISO 8601 or regional formats), and host timezone override with a searchable IANA picker (used for schedules, formatted timestamps, and `TZ` seeding).
- **Storage**: Default **App Data** roots (ZFS datasets or host directories), bulk ZFS dataset migration for plain-folder apps, and reusable **Folder Sets** (`Media`, `Downloads`, `Photos`, `Backups`).
- **Extensions**: Manage host integrations and optional engine extensions.
- **Catalogs**: Add, reorder, disable, or refresh HTTPS [catalogs](catalogs.md) (including community and private catalogs).
- **Maintenance**: Toggle automatic updates globally or per stack, configure the nightly update window, and manage daily ZFS restore-point schedules and age-based retention (persistent jails opt in individually).
- **Names**: Pair or link a [names provider](networking.md#names-and-local-https) (`daemonless/reverse-proxy`), view root CA trust status, and configure **Self-HTTPS** for `fjord` itself.
- **Account**: View active 30-day browser sessions, sign out remote devices, update username/password, and configure **step-up password confirmation** (hourly re-authentication for container shells, host capability/mount edits, and GPU passthrough changes).
