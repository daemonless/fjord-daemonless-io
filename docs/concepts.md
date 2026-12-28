---
title: "Architecture & Core Concepts"
description: "How fjord models container orchestration on FreeBSD and Linux: filesystem-first stacks, Podman and AppJail engines, catalog manifests, storage boundaries, and continuous health checks."
---

# Architecture &amp; Core Concepts

The FJORD ecosystem is intentionally split into three independent pieces so nothing locks you into a single UI or appliance OS:

| Piece | What It Is | Who Uses It |
| :--- | :--- | :--- |
| **1. FJORD Specification** ([`spec.md`](spec.md)) | An open, vendor-neutral extension (`x-fjord`) on top of standard Compose files, published with JSON Schemas (`fjord-compose-v1.json`, `fjord-catalog-v1.json`). | `fjord`, [Sylve](https://sylve.io), [FreeCORE](https://freecore.org), and any custom CLI or UI. |
| **2. FJORD Catalogs** ([`catalogs.md`](catalogs.md)) | Static HTTPS app and base-image feeds (`catalog.json`, `manifests/*.yaml`, `icons/`), hosted at `catalog.daemonless.io` or published by anyone with `fjord-catalog`. | Consumed directly by `fjord`, Sylve, and FreeCORE; built from standard image repos. |
| **3. The `fjord` App** (`fjordd` + Web UI + [`fjord` CLI](cli.md)) | The reference single-host container and jail manager for FreeBSD (Podman &amp; AppJail) and Linux (Podman). | Administrators wanting one-click app installs, persistent OS jails, ZFS restore points, and plain files on disk. |

```mermaid
flowchart LR
    Spec["FJORD Spec\n(Compose + x-fjord)"] -. defines .-> Cat["Static HTTPS Catalogs\n(catalog.daemonless.io / custom)"]
    Cat --> Fjord["fjord App\n(Reference Web UI &amp; CLI)"]
    Cat --> Sylve["Sylve"]
    Cat --> FreeCORE["FreeCORE"]
```

---

## Filesystem as Source of Truth

The `fjord` app is built around one core rule: **the filesystem is the source of truth**. Rather than locking container definitions inside an internal database, `fjordd` reads and writes standard Compose files (or AppJail director bundles) and `.env` files directly on disk, driven identically by the web UI and the [`fjord` CLI](cli.md).

```text
/var/db/fjord/
├── fjordd.sock             # Root-only local Unix socket for the fjord CLI
├── settings.json           # Storage roots, Folder Sets, catalogs, names link
├── auth.json               # Hashed administrator credentials & active sessions
└── stacks/<stack-id>/
    ├── compose.yaml            # Podman engine specification
    ├── appjail-director.yml    # AppJail director orchestration spec (FreeBSD)
    ├── Makejail                # AppJail build recipe (FreeBSD)
    ├── .env                    # Configured variables, ports & paths
    └── state.json              # Engine binding, pinned/rollback digests, recovery policy
```

Because there are no opaque lock files, operators can version `/var/db/fjord/stacks/` in Git, inspect files with standard shell tools, or invoke `podman-compose` / `appjail-director` directly.

---

## 1. Stacks

A **stack** is a self-contained application deployment: either a single container (such as Radarr or Caddy) or a multi-service topology (such as Immich with PostgreSQL, Redis, and machine-learning sidecars, each placed on the right LAN or private network).

```mermaid
flowchart TD
    Catalog["1. Catalog Manifest &amp; Plan"] --> Alloc["2. Workspace /var/db/fjord/stacks/&lt;id&gt;"]
    Alloc --> Synth["3. Write compose.yaml / Director Bundle &amp; .env"]
    Synth --> Preflight["4. Pre-flight Checks (Ports, Wire Probe &amp; Folders)"]
    Preflight --> Engine{"5. Runtime Engine"}
    Engine -->|FreeBSD Podman| PodBSD["podman-compose + ocijail"]
    Engine -->|FreeBSD AppJail| App["appjail-director + Makejail"]
    Engine -->|Linux Podman| PodLin["podman-compose + crun/runc"]
    PodBSD --> Watch["6. Stay-Up Watch &amp; Optional HTTPS Name"]
    App --> Watch
    PodLin --> Watch
```

---

## 2. Container Engines

`fjord` decouples application manifests from the execution backend:

| Characteristic | FreeBSD Podman | FreeBSD AppJail | Linux Podman |
| :--- | :--- | :--- | :--- |
| **Specification** | `compose.yaml` | `appjail-director.yml` + `Makejail` | `compose.yaml` |
| **Orchestrator** | `podman-compose` | `appjail-director` | `podman-compose` |
| **Runtime** | `ocijail` (`jail(8)`) | Native `jail(8)` via AppJail | `crun` / `runc` |
| **LAN Networking** | `cni-epair` (VNET bridge/VLAN) | VNET / bridge or `appjail-nat` | `macvlan` + `netavark` |
| **Remote Volumes** | Native NFS named volumes | Host-mounted paths | Native NFS &amp; SMB named volumes |
| **Kernel Hints** | `org.freebsd.jail.*` annotations | Director jail template parameters | Capabilities, devices &amp; SELinux `:z` |

On FreeBSD, Podman and AppJail coexist on the same host and can be chosen per stack at install time.

---

## 3. Catalogs &amp; Manifests

The App Store consumes static HTTPS **catalogs** (`catalog.json`, `manifests/<id>.yaml`, and `icons/`). See [Catalogs &amp; Publishing](catalogs.md) for the full guide to built-in feeds and publishing your own catalog.

- **OS-aware defaults**: Fresh FreeBSD hosts enable the **Daemonless** catalog (`155+` native FreeBSD images, stacks, and appliances) plus **FreeBSD Bases** and **Linux Bases** for persistent jails and containers; fresh Linux hosts enable the verified **LinuxServer** catalog (`180+` install-tested Linux images) plus multi-OS Daemonless appliances.
- **Multi-catalog merge**: Add community, private, or custom HTTPS catalogs in **Settings -> Catalogs** (or refresh via `fjord catalog refresh`). `fjordd` filters entries by host OS and CPU architecture (`amd64` / `arm64`).
- **Community catalogs**: On FreeBSD, [AppJail Makejails](https://github.com/AppJail-makejails/central/blob/main/fjord.md) publishes an official AppJail OCI catalog at `https://appjail-makejails.github.io/central/v1/AppJail`.
- **Release channels &amp; SBOMs**: Manifests expose release trains (`latest`, `pkg`, `pkg-latest`), install-time choices (`database=postgres`), typed settings, GPU hardware hints, and image SBOMs used to compute package-level update diffs.

---

## 4. Storage Boundaries

`fjord` separates internal container state from shared user libraries:

```text
Storage Layout
├── App Data Root (/var/db/fjord/containers/ or ZFS dataset)
│   ├── radarr/config/          <-- App config, SQLite DBs, logs
│   └── immich/postgres/        <-- Internal database files
└── Folder Sets (ZFS datasets / NFS / SMB)
    ├── /tank/media/movies/     <-- Shared media pools mapped across stacks
    └── /tank/downloads/
```

- **App Data**: Internal state directories created automatically with the container's `PUID`/`PGID` (and labeled for SELinux on enforcing Linux hosts). When the App Data root lives on ZFS, each new app gets its own child dataset (`zroot/containers/<stack>`) to support per-app restore points and clean rollback; existing plain-folder apps can be migrated into datasets from **Settings → Storage**, and stateless apps are labeled **No app data**.
- **Folder Sets**: Reusable host path groups (`Media`, `Downloads`, `Photos`, `Backups`) defined once in **Settings → Storage** and attached in one click during install.

---

## 5. Daemon-Owned Verification, History &amp; Health

Delayed outcomes belong to `fjordd`, never to an open browser tab:

1. **Pre-flight**: Probes ports, validates LAN/VLAN wire subnets and IP collisions, checks image architecture availability, and creates App Data directories or ZFS datasets before launch.
2. **Post-action stay-up watch**: Every install, update, apply, and rollback watches the target containers or jails to verify they stay running, then registers any requested [HTTPS name](networking.md#names-and-local-https).
3. **History &amp; continuous health**: Background loops monitor container exit codes, restart counts, healthchecks, engine sockets, PF anchors, and `cni-epair` versions, triggering per-stack recovery policies (`do nothing`, `restart`, `stop`), recording durable action history with secret-redacted failure log excerpts, collapsing repeated unattended failures into counted notices, and surfacing host issues in a persistent banner.

---

## 6. Lifecycle Summary

See the [FJORD Specification](spec.md) for the wire schema and provider contracts:

- **Install**: Computes the install plan (`/api/apps/<id>/plan`), runs pre-flight, provisions App Data folders, writes `.env` and compose/director files, launches the stack, verifies stay-up health, and registers its optional HTTPS name.
- **Update &amp; Rollback**: Diffs versions and SBOM packages, pulls new images safely before teardown, watches new containers for 30 seconds, and records previous digests for one-click rollback.
- **Delete**: Verifies the stack is stopped, removes containers/jails, private networks, and registered proxy names, and preserves App Data on disk unless `--purge-data` / data deletion is explicitly confirmed.

---

## 7. How fjord Compares

| Tool | Primary Model | State Storage | FreeBSD Jails / ZFS | Best Fit |
| :--- | :--- | :--- | :--- | :--- |
| **fjord** | Compose + AppJail stack manager &amp; app store | Plain files on disk (`compose.yaml`, `.env`, `state.json`) | Native (`ocijail` + AppJail + per-app ZFS datasets &amp; restore points) | Single-host FreeBSD or Linux servers wanting app-store convenience with plain Compose files |
| **Portainer** | Multi-environment Docker / K8s dashboard | Internal database | Linux-only | Teams managing many Docker or Kubernetes clusters |
| **Dockge** | Lightweight `compose.yaml` web editor | Plain `compose.yaml` files on disk | Linux-only (no jail/ZFS/SBOM/LAN awareness) | Linux users who only want a browser YAML editor |
| **Komodo** | Multi-server build &amp; GitOps automation | MongoDB / database | Linux-only | Multi-host CI/CD and Git-driven Docker fleets |
| **Bastille / `iocage`** | Traditional FreeBSD jail managers | Host jail fstab &amp; rc scripts | Native FreeBSD base-system jails &amp; ZFS | Hand-crafted FreeBSD base jails (`pkg` / source pets) |
| **Sylve / FreeCORE** | Full FreeBSD hypervisor / NAS platforms | Platform state + ZFS | Native Bhyve VMs, Jails, ZFS pools &amp; Daemonless images | Full VM + storage appliance management on FreeBSD |

---

## 8. For FreeBSD Jail Administrators

If you manage FreeBSD servers with `jail.conf`, `bastille`, `iocage`, or raw `appjail`, here is the exact boundary of what `fjordd` touches on your host:

- **Contained state tree**: All `fjord` state lives under `/var/db/fjord/` (`stacks/`, `settings.json`, `auth.json`, `history/`, `backups/`) and your configured App Data dataset (for example `zroot/containers/<stack>`). Stopping or uninstalling `sysutils/fjord` leaves your running containers, jails, `compose.yaml` files, and ZFS datasets intact.
- **Explicit host setup**: `fjordd` never silently rewrites `/etc/pf.conf`, `/etc/rc.conf`, or `/boot/loader.conf` behind your back. **Setup** and **System → Checks** show every missing Packet Filter anchor (`cni-rdr/*`, `appjail-nat/*`, or `netavark`) and service toggle with the exact shell command or a one-click **Set up** action.
- **Migrating from `bastille` or `iocage` pet jails**: `fjord` manages both immutable OCI/AppJail application stacks and persistent base-OS jails/containers (created from **Create your own** with in-place package and `rc.d` daemon management). To migrate an app (such as Radarr, Plex, or Jellyfin) from a `bastille` or `iocage` jail into a catalog stack, install the app in `fjord`, stop both instances, copy the application's config directory (for example `/usr/local/radarr` or `/config`) into `/var/db/fjord/containers/<stack>/config`, fix UID/GID ownership (`1000:1000`), and start the `fjord` stack. Standalone `podman run` containers and `appjail` jails can be converted directly in place via **Adopt**.
- **Catalog provenance &amp; independence**: The default FreeBSD catalog is built openly from the [Daemonless](https://github.com/daemonless) repositories using `dbuild` and FreeBSD VM integration tests, publishing per-image SBOMs (`sbom.json`). You can also attach community catalogs such as [AppJail Makejails](https://github.com/AppJail-makejails/central/blob/main/fjord.md) (`https://appjail-makejails.github.io/central/v1/AppJail`), disable the default catalog, or host your own static HTTPS catalog in **Settings → Catalogs**; installed stacks continue running from `/var/db/fjord/stacks/` even if a catalog URL is offline.

---

## 9. When Not to Use fjord

`fjord` stays deliberately focused on single-host container and jail stacks. Another tool will serve you better when you need:

- **Multi-node high availability or auto-scaling**: Use Kubernetes, Nomad, or AppJail Overlord if workloads must fail over automatically across machines.
- **Untrusted multi-tenant hosting**: Anyone signed in to `fjord` holds root-equivalent authority on that host (see [Security &amp; Threat Model](security.md)).
- **Virtual machines or ZFS pool administration**: Use [Sylve](https://sylve.io) for Bhyve VMs alongside jails, or [FreeCORE](https://freecore.org) for dedicated NAS pool and share management.
- **Hand-crafted FreeBSD base-system pet jails**: Keep using `jail.conf` or `bastille` for long-lived SSH/build hosts customized by hand.
