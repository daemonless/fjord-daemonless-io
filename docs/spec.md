---
title: "FJORD Specification"
description: "FreeBSD Jail Orchestration Runtime Descriptor: a vendor-neutral standard for packaging, distributing, and orchestrating OCI container applications on FreeBSD and Linux."
---

# FJORD Specification (Draft)

**FreeBSD Jail Orchestration Runtime Descriptor**<br>
**Status**: Draft. Manifests and catalogs on the wire say format version `0.1` (with `min_catalog_version: "0.2"` for newer capability gates); the [implementation status](#implementation-status) table says what fjord 0.6 and the daemonless catalog implement today, and what is still a proposal.<br>
**Schemas** (canonical source in [`daemonless/fjord-catalog/schemas/v1/`](https://github.com/daemonless/fjord-catalog/tree/main/schemas/v1)): [`fjord-compose-v1.json`](schemas/fjord-compose-v1.json) (manifest) &middot; [`fjord-catalog-v1.json`](schemas/fjord-catalog-v1.json) (catalog index) &middot; [`fjord-sources-v1.json`](schemas/fjord-sources-v1.json) (sources config) &middot; [`fjord-directory-v1.json`](schemas/fjord-directory-v1.json) (hub directory)<br>
**Scope**: Metadata and Orchestration Schema for OCI Containers and Jails on FreeBSD and Linux<br>
**Author**: Michael Johnson (`michaeljohnson@ahze.net`)

---

## 1. Overview

The FJORD specification defines an open, vendor-neutral standard for packaging, distributing, and installing OCI container applications on FreeBSD and Linux. The objective is to deliver a frictionless, "one-click" app store experience while preserving 100% upstream compatibility with standard OCI images and the Compose specification.

Standard container tooling is inherently Linux-centric. FJORD extends standard Compose files with FreeBSD jail parameters, AppJail bundles, per-service stack networking, typed install variables, and install-time choices, with declarative ZFS dataset properties ([§2.9](#29-host-proposed)) and portable hardware passthrough hints ([§2.12](#212-hardware-hardware-passthrough-hints)) proposed, without breaking upstream compatibility.

### 1.1 Problem Statement: Horizontal Standard vs. Vertical Appliance

Installing self-hosted OCI applications on FreeBSD historically required manual, host-level provisioning:

- Creating tuned ZFS datasets (recordsize, compression).
- Configuring devfs hardware passthrough rules (e.g. `/dev/drm/*` for GPU acceleration).
- Setting up VNET network bridges and Packet Filter (PF) redirection anchors.
- Assigning specific kernel jail parameters (e.g. `allow.mlock`, `allow.sysvipc`).

None of these host requirements can be expressed in a standard upstream `compose.yaml`.

In the Linux ecosystem, platforms such as CasaOS, TrueNAS SCALE, and Umbrel solved this UX friction by constructing **vertical silos**: they deliver a smooth "one-click" experience, but only by locking the administrator into a proprietary operating system distribution, a captive UI, and an opinionated orchestrator.

FreeBSD already possesses superior kernel primitives for container isolation and storage. **FreeBSD does not need a proprietary vertical appliance; it needs an open horizontal standard.**

FJORD defines a vendor-neutral schema for host-level hints and UI orchestration. By decoupling the application definition from the execution client, FJORD enables any compliant tool, whether a web UI like `fjordd`, a management platform like Sylve, or a headless CLI, to deliver automated container management on native FreeBSD and Linux.

### 1.2 Goals

- **Vendor-Neutrality**: Establish an open, horizontal specification that any UI, CLI, or orchestration tool can adopt.
- **Frictionless UX**: Enable a streamlined app-store experience without requiring a dedicated appliance OS.
- **Upstream Compatibility**: Build upon standard OCI formats and the Compose specification. Maintainers append extension metadata; they do not rewrite deployment logic.
- **Native Primitive Integration**: Expose FreeBSD Jails, ZFS, VNET, and devfs declaratively within the app manifest.
- **Declarative Host Provisioning**: Shift host provisioning (ZFS dataset creation, UID/GID permission mapping, devfs rules) into an automated pre-flight phase, eliminating fragile in-container init scripts.

### 1.3 Non-Goals

- **Mandating an Execution Client**: FJORD is strictly a metadata and orchestration specification. It does not dictate the implementation language or user interface of tools implementing the spec.
- **Creating a New Container Runtime**: The standard relies entirely on existing OCI runtimes (`ocijail`, `runj`, `crun`, `runc`) and container engines (`podman`, `appjail`).
- **Replacing Custom Jail Managers**: FJORD targets containerized application workloads. It does not replace raw jail managers (such as Bastille or standard AppJail) for users constructing manual FreeBSD environments from source.
- **Defining Container Internal Architecture**: FJORD dictates how an application interfaces with the host system, not how internal services or databases are structured.

### 1.4 Security &amp; Threat Mitigation

`x-fjord` adds no execution hooks of its own: it is declarative metadata and typed variables, and clients create folders and apply permissions through their own routines rather than running scripts from `x-fjord`. A manifest is still a Compose file (and may carry an [AppJail bundle](#210-appjail-the-appjail-bundle)), so it runs what its images, Compose services, and Makejail say; adding a catalog means trusting it.

### 1.5 System Assumptions

A compliant FJORD host environment provides:

- **FreeBSD 15+ or Linux**: FreeBSD 15+ for modern jail parameters and OCI jail runtimes (`ocijail`, `appjail`), or Linux with rootful Podman.
- **ZFS**: Recommended on FreeBSD. When the client's app data root lives on ZFS, `fjord` creates a per-app child dataset (`<root>/<stack>`) for `zfs_dataset` variables; creating datasets with custom `zfs_properties` tuning is proposed.
- **OCI-Compliant Runtime**: An engine capable of pulling OCI images and, on FreeBSD, applying jail annotations (e.g. Podman with `ocijail`, or AppJail).
- **VNET / Bridge / Macvlan Support**: Kernel VNET support (`if_epair` on FreeBSD) or macvlan/bridge networking (on Linux) for network-isolated workloads.
- **Privilege Escalation**: Administrative access for pre-flight folder creation, network setup, and permission application.

---

## Implementation status

What fjord 0.6 and the daemonless catalog implement today, and what this draft still proposes. Proposed items are open for discussion; nothing published depends on them.

| Area | Implemented | Proposed |
| :--- | :--- | :--- |
| [`info`](#21-info-application-metadata) | `id`, `name`, `description`, `notes`, `category`, `class` (`service`, `stack`, `part`), `icon`, `version`, `upstream_url`, `web_url`, `web_port` / `web_https` (the Open link), `own_origin`, `name_env` (`{name}`, `{names}`, `{proxy}`), `only_for_archs` | `requires`, `health_url`, classes `agent` / `gui` |
| [`variables`](#22-variables-install-prompts) | types `port`, `string`, `secret`, `path`, `zfs_dataset` (a per-app ZFS child dataset when the app data root is a dataset mountpoint, else a folder), `image_tag`, `public_url` (`needs: domain`), `bool`, `int`, `choice`, `size`; `label`, `default`, `optional`, `level`, `generate`, `format` (`hex`, `base64`, `password`), `behind_proxy`, `host_permissions`, `image`, `on`/`off`, `min`/`max`, `options`; required secrets are generated (64 hex chars, 32-byte standard base64 when `format: base64`, a 20-char mixed-case/digit/symbol password when `format: password`, or 20 unambiguous letters and digits for `login.password`) | `network_interface`; `zfs_properties` tuning |
| [`variants`](#23-variants-image-tags) | the image's tags to pick from (`id`, `label`, `default`, `version`, `aliases`); the client asks the registry what each tag is built for | - |
| [`networking`, `hostnames`](#24-networking-and-hostnames-stacks) | per service `default` or `private`, `*` for the rest; the variable each service is found by | - |
| [`choices`](#25-choices-questions-at-install) | a database (`sqlite`, `postgres`, `mariadb`, `external`) or a part, with everything each answer adds, drops, sets and asks for | - |
| [`login`](#26-login-app-sign-in) | `user`, `password` (a literal default or `${VAR}`), and `note`, shown beside Open so the person knows how to sign in | - |
| [`provides.names`](#27-providesnames-names-and-https) | `port`, `key`, `setup_token`, `client_url`, `client_id`, `client_name` on an app that gives other stacks names and HTTPS over the `/api/v1` provider API, or a linked external provider | - |
| [`appjail`](#210-appjail-the-appjail-bundle) | the AppJail bundle (`director`, `makejail`, `template_conf`, `env_defaults`, `extras`), run as-is by `appjail-director`; each choice option carries its AppJail form | - |
| [Jail annotations](#28-freebsd-jail-annotations) | `org.freebsd.jail.*` in a service's `annotations:` | - |
| [`host`](#29-host-proposed) | - | `vnet_required`, `vnet_bridge`, `min_freebsd_version` (`devfs_rules` superseded by [`hardware`](#212-hardware-hardware-passthrough-hints)) |
| [`requires`](#211-requires-host-capabilities) | `x-fjord.requires` and catalog `requires` passthrough in `fjord-catalog`, plus fail-closed client pre-flight gating in fjord 0.6 (`linuxulator`, `gpu`, `gpu-cuda`, and unknown tokens) | additional capability tokens |
| [`hardware`](#212-hardware-hardware-passthrough-hints) | `hardware.gpu` (`mode`, `api`, `vendors`, `reason`, `env`, `hint`, `services`) in fjord 0.6 and `fjord-catalog` | extensible to `audio`, `serial`, `tun` |
| [Catalog](#3-catalog-distribution) | per catalog `catalog.json` (with `kind` `apps` or `bases`, `os`, `requires`, `min_catalog_version`, stack `parts`, and curated `bases[]` OS catalogs), `manifests/<id>.yaml` (including `x-fjord.min_catalog_version`), `icons/`, plus `sources.json` and `catalogs.json` directory; several catalogs merged in one store by base URL, filtered by host OS and `min_catalog_version` | `catalog_version`, per-app `updated`, `hardware` summary |
| [Install](#41-install) | manifest -> choices -> app data location -> generated secrets -> pre-flight (`min_catalog_version`, `requires`, ports, addresses, the tag's architecture), refused before anything is written -> app data folders / ZFS datasets -> networks -> `.env` -> engine -> stay-up check and optional name | `min_freebsd_version` checks, `zfs_properties` tuning |
| [Teardown](#42-teardown) | stop and remove; app data kept unless the user asks to delete it; deleting with data destroys the app's dataset and the snapshots fjord took for it (including on a shared dataset); a private network and any names given to the stack go with it | - |
| [Update](#43-update) | per service or across behind stacks (**Update all**): version change + SBOM package diff; pre-update ZFS snapshot; recreate + 30 s health watch; **Roll back** restores the image and offers data restore; **Keep up to date** applies rebuilds and minor versions in a nightly window after a 24 h soak and undoes failed runs | a prompt for variables a new manifest adds |
| [History](#44-history) | durable record per stack of what happened (install, update, roll back, restore, start, stop, delete) and who triggered it (a person or automatic), with secret-redacted failure log excerpts | - |

### Engine Materialization Matrix

A single catalog manifest can target both engines, while the files written into `/var/db/fjord/stacks/<stack>/` match the chosen engine:

| Capability | Podman Engine (FreeBSD &amp; Linux) | AppJail Engine (FreeBSD) |
| :--- | :--- | :--- |
| **On-disk files** | `compose.yaml` (`x-fjord` stripped) + `.env` | `appjail-director.yml` + `Makejail` + `template.conf` + `.env` |
| **Docker / Compose portability** | Runs unmodified with `podman-compose` or `docker compose` | Native FreeBSD `appjail-director` bundle (requires `x-fjord.appjail` in the manifest) |
| **Per-app ZFS datasets &amp; restore points** | Supported on ZFS App Data roots | Supported on ZFS App Data roots |
| **SBOM diffs, 30 s watch &amp; Roll back** | Supported (per service &amp; **Update all**) | Supported (per service &amp; **Update all**) |
| **LAN &amp; private stack networks** | FreeBSD `cni-epair` / `netavark`; Linux `macvlan` / `netavark` | FreeBSD VNET `virtualnet` / bridge (`dhclient` or static) |
| **Named remote volumes (`nfs://` / `smb://`)** | Supported (`nfs://` on FreeBSD &amp; Linux; `smb://` on Linux) | Host-mounted directory paths only |

---

## 2. Application Manifest

A manifest is a Compose file with one extra top-level block, **`x-fjord`**. Everything outside `x-fjord` is ordinary Compose and MUST stay valid Compose: `podman-compose` runs it with the values from `.env`.

This is radarr's manifest as the daemonless catalog publishes it, shortened:

```yaml title="manifests/radarr.yaml"
name: radarr
services:
  radarr:
    image: ghcr.io/daemonless/radarr:latest # (1)
    restart: unless-stopped
    annotations:
      org.freebsd.jail.allow.mlock: "true" # (2)
    environment:
      - PUID=${PUID}
      - PGID=${PGID}
      - TZ=${TZ}
    volumes:
      - ${CONFIG_DATA}:/config # (3)
      - ${MOVIES_PATH}:/movies
    ports:
      - ${WEB_PORT}:7878

x-fjord:
  version: "0.1" # (4)
  info:
    id: radarr
    name: Radarr
    description: Automated movie collection manager.
    category: Media Management
    class: service
    icon: icons/radarr.svg # (5)
    web_port: ${WEB_PORT} # (6)
    upstream_url: https://github.com/Radarr/Radarr
    web_url: https://radarr.video/
  variables:
    - name: WEB_PORT
      label: Web UI
      type: port
      default: "7878"
    - name: CONFIG_DATA
      label: Configuration directory
      type: zfs_dataset
      default: config # (7)
      host_permissions:
        uid: 1000
        gid: 1000
        mode: "755"
    - name: MOVIES_PATH
      label: Movie library
      type: path
      default: ""
      optional: true
    - name: PUID
      label: User ID for the application process
      type: string
      default: "1000"
    # PGID, TZ: the same shape
  variants:
    - id: latest
      label: Latest
      default: true
    - id: pkg
      label: FreeBSD quarterly packages
  appjail: # (8)
    director: "..."
    makejail: "..."
    template_conf: "..."
    env_defaults: "..."
```

1.  **Image**: a standard OCI reference. In a FreeBSD catalog it points to a FreeBSD-native image; in a Linux catalog it points to a Linux image.
2.  **Jail annotation**: passed by ocijail to `jail_set(2)`. See [2.8](#28-freebsd-jail-annotations).
3.  **Variable references**: `${NAME}` in the compose is filled from `.env`, which the client writes from the `variables` answers; placeholders stay in `compose.yaml` rather than being substituted in place.
4.  **Format version**: `"0.1"` for everything this page describes. Manifests that require newer client features (such as `requires` or required `hardware`) also declare top-level `x-fjord.min_catalog_version` (for example `"0.2"`), which clients enforce during both catalog browsing and direct manifest installs.
5.  **Icon**: a path relative to the catalog, see [3](#3-catalog-distribution).
6.  **Web port**: the host side of the port the web UI is published on, so the client can link to it.
7.  **App data**: a relative default is a folder under the client's app data location, made with `host_permissions`.
8.  **AppJail bundle**: the same app for AppJail, rendered by the catalog. See [2.10](#210-appjail-the-appjail-bundle).

The top-level `name` is the app id. A client names the project after the stack it installs instead, and drops `container_name`, so the same app can be installed twice.

---

### 2.1 `info` (Application Metadata)

| Field | Required | Description |
| :--- | :--- | :--- |
| `id` | Yes | The app id: lowercase letters, digits, `.`, `_`, `-`. Matches the catalog entry and the manifest's file name. |
| `name` | Yes | Human-readable title. |
| `description` | Yes | One or two sentences on what the app does. |
| `notes` | No | Optional short Markdown setup notes displayed in the install wizard (kept separate from README-only documentation). |
| `category` | Yes | A grouping for the store (`Media`, `Storage`, `Network`, ...). |
| `class` | Yes | `service`, `stack` or `part` (see below). |
| `icon` | No | Path to the icon, relative to the catalog (`icons/<id>.svg` or `.png`). |
| `version` | No | The upstream version of the default tag. |
| `upstream_url` | No | The upstream project (source repository). |
| `web_url` | No | The upstream project's website. |
| `web_port` | No | The host port of the web UI: a literal (`"8096"`) or a variable reference (`${WEB_PORT}`). Gives the app an **Open** link. |
| `web_container_port` | No | Integer container-side port serving the web UI (`1`–`65535`). Lets VNET/LAN-switch engines link directly to the container's IP even when no host NAT `ports:` mapping is declared. |
| `web_https` | No | `true` when the web UI answers over HTTPS. |
| `own_origin` | No | `true` when the app checks `Origin` and `Referer` against its own address (e.g. UniFi), so a [names provider](#27-providesnames-names-and-https) forwards those headers as the backend's own origin. |
| `name_env` | No | A map of `VAR: template` filled when a [names provider](#27-providesnames-names-and-https) gives, changes, or removes the app's names: `{name}` for the primary hostname (e.g. `sabnzbd.apps.lan`, without scheme), `{names}` for all of its hostnames comma-separated, and `{proxy}` for the provider's source subnets or host addresses comma-separated. Used by apps that check a host allowlist (SABnzbd), trust only their reverse proxy (Home Assistant's `trusted_proxies`), or take a public URL in `.env` (`https://{name}`). |
| `only_for_archs` | No | The architectures the image is built for, in FreeBSD `uname -p` spelling (`amd64`, `aarch64`), when it is not built for every one. The catalog entry's `architectures` normalizes them to Go/OCI spelling (`amd64`, `arm64`). |

Two additional `info` fields are proposed but not implemented yet: `requires` (an array of `{id, optional, reason}` application dependencies) and `health_url` (a relative HTTP path to probe and open instead of `/`).

#### Application classes (`class`)

- **`service`**: one container that runs and serves. The client shows its state and, with `web_port`, an **Open** link.
- **`stack`**: several services that make one application (an app with its database, cache, or worker). The compose holds all of them; [`networking` and `hostnames`](#24-networking-and-hostnames-stacks) say where each goes and how the others find it.
- **`part`**: a component image built to run as part of a `stack` (for example `immich-server` inside `immich`, or `weavestream-api` and `weavestream-worker` inside `weavestream`). Catalogs omit `part` repos from the top-level `apps` list and record them in their stack's `parts` array instead, so searching a part's name in the store finds its stack.
- **`cli`**: a run-once tool. Catalogs leave these out; a client never installs one.
- **`agent`**, **`gui`**: reserved (proposed): a daemon with no web UI, and a graphical app.

#### Icons

1. **Square**: 1:1. A vector SVG has a square `viewBox`.
2. **Size**: raster icons 256×256 to 512×512 px. **At most 64 KB**.
3. **Format**: PNG, WebP or SVG. An SVG holds no scripts and loads nothing (deciding the format from the bytes rather than the file extension is proposed).
4. **No baked shadows**: clients draw their own.
5. **Cached locally**: the catalog copies repo icons into `icons/<id>.<ext>`, and the client fetches and caches each app's `icon` (relative or URL) when refreshing a catalog so the store never depends on external links at render time.

---

### 2.2 `variables` (Install Prompts)

Each variable is a prompt in the install wizard and a line in `.env`. The compose reads it as `${NAME}`.

| Field | Required | Description |
| :--- | :--- | :--- |
| `name` | Yes | The environment variable name. Unique in the manifest. |
| `type` | Yes | One of the types below. An unknown type is treated as `string`. |
| `default` | No | The value offered. Always a string; `""` when omitted. |
| `label` | No | The prompt shown to the user. |
| `optional` | No | `true`: may be left empty. Default `false`. |
| `level` | No | Where the wizard shows it: `primary` (up front), `options` (changed sometimes) or `advanced` (rarely). When absent, the client decides from the type. |
| `generate` | No | Secrets only. `false`: a value only its owner has (a tunnel token, an API key), which the user MUST type. See below. |
| `format` | No | Secrets only. Shape of a generated secret: `hex` (default), `base64`, or `password`. See below. |
| `host_permissions` | No | `zfs_dataset` only: `uid`, `gid` and octal `mode` for the folder the client makes. Default `1000`, `1000`. |
| `image` | `image_tag` only | The image whose tag this variable picks (`ghcr.io/daemonless/immich-server`). |
| `on`, `off` | No | `bool` only: strings written when switched on or off. Default `"true"` and `"false"`. |
| `min`, `max` | No | `int` only: inclusive integer bounds checked before install. |
| `options` | `choice` only | Allowed answers for a `choice` variable, each a scalar string or `{value, label}`. |
| `needs` | No | `public_url` only. `domain`: the address must be `https://` with a host name, not an IP or a bare host name. See below. |
| `behind_proxy` | No | The value this variable takes when the app is served through a reverse proxy. See below. |

#### Types

| Type | Prompt | Behavior |
| :--- | :--- | :--- |
| `string` | Text field | Any text. |
| `bool` | Toggle | Writes `on` or `off` (default `"true"` / `"false"`). A `string` (or untyped) variable whose default is `"true"` or `"false"` is treated as `bool`. |
| `int` | Number field | An integer, checked against `min` and `max` when set. |
| `choice` | Dropdown | One of `options`. |
| `size` | Size field | A positive integer with a unit (`512m`, `50g`, `1TB`), matching `^[1-9][0-9]*[kmgtKMGT][bB]?$`. |
| `secret` | Masked field | A password or key. See **Secrets** below. |
| `port` | Port number | 1–65535. Checked for a clash with ports in use before install. |
| `path` | Host folder picker | An absolute host path. An empty default asks for the user's own folder (a media library); with `optional: true` it may stay empty. |
| `zfs_dataset` | App data folder | A folder or per-app ZFS child dataset subdirectory the client makes for the app. A relative default resolves under the client's app data location and the stack's own dataset or folder; the client applies `host_permissions`. |
| `image_tag` | Tag picker | The tag of the image named by `image`, in a stack that runs several images. It follows the tag picked for the stack unless the user changes it; the client lists the tags the registry publishes for that image. |
| `public_url` | Address field | The address the app is opened at (links in mail it sends, sign-up checks). `http://` or `https://` with a host, optionally a port and path. The client suggests one from where the install puts the app. With `needs: domain`, only `https://` and a domain name. |

#### Secrets

A secret's `default` is a placeholder (`changeme`, `your-encryption-key-here`), never a value to install: every install that kept it would share the same password.

- A **required** secret (`optional` not `true`) that the user leaves empty MUST be generated by the client: fjord generates 64 random hex characters by default (`format: hex`), 32 random bytes encoded as standard base64 when **`format: base64`** is set, a 20-character password guaranteed to include lowercase, uppercase, a digit, and a safe symbol (`!%*-_+=?`) when **`format: password`** is set, or 20 unambiguous letters and digits when [`login.password`](#26-login-app-sign-in) points at the variable without an explicit `format`, and names the variable in its output. Explicit `format` takes precedence over the default `login.password` generator.
- With **`generate: false`** the value cannot be made up (a tunnel token from a provider's dashboard). The client asks for it and does not install without it.
- An **optional** secret left empty stays empty: for some apps empty means "off".
- On a reinstall over kept app data, the client SHOULD reuse the secrets the data was set up with; new ones would lock the app out of its own database.

#### Public addresses and reverse proxies

Some apps refuse any address but an `https://` one with a domain name: passkeys (WebAuthn) are bound to a domain, and browsers allow them only over HTTPS. `needs: domain` on a `public_url` says so. A client that gives the app a name through a reverse proxy fills the address from that name; it MUST NOT fill it from the host's own address, and it SHOULD refuse an IP, a bare host name or `http://` before install rather than leave the app failing to start. A client without a proxy asks for the address, and the variable's `label` says what it has to be.

```yaml
- name: APP_URL
  type: public_url
  label: Public HTTPS URL of Pocket ID, e.g. https://auth.example.com
  needs: domain
```

`behind_proxy` is the value a variable takes when the app is served through a reverse proxy: an app that trusts `X-Forwarded-*` headers only when told to, for example. A client that puts a proxy in front of the app sets the variable to this value and shows it; the user may change it. Otherwise the `default` applies, and it MUST be the value that is safe without a proxy.

```yaml
- name: TRUST_PROXY
  type: string
  default: "false"
  behind_proxy: "true"
```

A client that does not know either field ignores it and installs as before: the field is new meaning on an existing type, never a new type.

#### Path placeholders

Host paths, and the defaults a [choice](#25-choices-questions-at-install) seeds, may contain:

- `{{base}}` or `{{appdata}}`: the client's app data location.
- `{{stack}}`: the stack's own folder name, so two installs of one app never share a folder.

---

### 2.3 `variants` (Image Tags)

The tags an image is published under, for the user to pick one at install.

```yaml
variants:
  - id: latest
    label: Latest
    default: true
  - id: pkg
    label: FreeBSD quarterly packages
  - id: pkg-latest
    label: FreeBSD latest packages
```

| Field | Description |
| :--- | :--- |
| `id` | The tag. |
| `label` | What the wizard shows. |
| `default` | `true` on the tag installed when the user picks none. |
| `version` | The upstream version of this tag, when set in the manifest. |
| `aliases` | Other tags that are the same build. |

The catalog entry repeats the list with each variant's `image` and `version` filled in. Before install the client asks the registry which architectures the chosen tag is built for, and refuses a tag with no build for the host.

---

### 2.4 `networking` and `hostnames` (Stacks)

A stack knows which of its services people open and which are its database and cache. The person installing it should not have to say.

```yaml
x-fjord:
  networking:
    immich-server: default     # the network the install was told to use
    immich-public-proxy: default
    "*": private               # a segment only this stack's services reach
  hostnames:
    database: DB_HOSTNAME      # the variable the others read to find it
    redis: REDIS_HOSTNAME
    immich-machine-learning: IMMICH_ML_HOST
```

- **`networking`** maps a service to `default` (the network the user picked for the install), `private` (a segment only this stack's services reach), or a network name used as it stands. `"*"` stands for every service not named.
- **`hostnames`** maps a service to the variable that carries its host name. With container DNS a service is reachable at its own name, so the client sets the variable to the service name. Nothing is allocated, and nothing is written back.

---

### 2.5 `choices` (Questions at Install)

A stack may ask a question at install: which database, or whether to run a part. **The compose as published is the default answer**: a client that ignores `choices` installs the default and gets a working app.

```yaml
x-fjord:
  choices:
    - id: database
      kind: database
      label: Database
      default: sqlite
      options:
        - id: sqlite
          label: SQLite
          env:
            GITEA__database__DB_TYPE: sqlite3
        - id: postgres
          label: PostgreSQL
          env:
            GITEA__database__DB_TYPE: postgres
            GITEA__database__HOST: postgres
          defaults:
            DATABASE_LOCATION: "{{base}}/{{stack}}/postgres"
          secrets: [GITEA__database__PASSWD]
          services: |
            postgres:
              image: ghcr.io/daemonless/postgres:17
              restart: always
              ...
          depends_on:
            gitea: [postgres]
          hostnames:
            postgres: GITEA__database__HOST
          appjail:
            director: "..."
    - id: machine_learning
      kind: part
      label: Machine learning
      default: "on"
      options:
        - id: "on"
        - id: "off"
          env:
            IMMICH_ML_ENABLED: "false"
          drop: [immich-machine-learning]
```

| Field | Description |
| :--- | :--- |
| `id` | The choice's id. |
| `kind` | `database` (which database the app uses) or `part` (a service to run or not). |
| `label`, `doc` | The question, and a sentence of help. |
| `default` | The id of the option the published compose already is. |
| `options` | The answers, each with the fields below. |

An option says what picking it changes. Every field is optional:

| Option field | Description |
| :--- | :--- |
| `id`, `label`, `doc` | The answer and its help text. |
| `env` | Variables to set. |
| `defaults` | Variables the added services need, as defaults the user may change. May use [path placeholders](#path-placeholders). |
| `secrets` | Variables to treat as required secrets (generated when left empty). |
| `services` | A compose fragment: services to add. |
| `depends_on` | Per existing service, the added services it waits for. |
| `drop` | Services to remove. |
| `hostnames` | The added services' share of [`hostnames`](#24-networking-and-hostnames-stacks). |
| `ask` | Values the user MUST give when this option is picked (a database they already run): `name`, `label`, `type` (`string` or `secret`), `default`, and `values` (allowed value → label) for a pick list. |
| `appjail` | The option's AppJail form: `director` (services to add to the director file), `files` (files they reference beside it), `hostnames` (director service → variable). |

---

### 2.6 `login` (App Sign-In)

When an app has a built-in default login or takes its initial credentials from environment variables, `x-fjord.login` declares them so the client can show how to sign in beside **Open**:

```yaml
x-fjord:
  login:
    user: admin
    password: ${ADMIN_PASSWORD}
    note: "Shown on the first-run screen if you change it later."
```

| Field | Description |
| :--- | :--- |
| `user` | A literal username (the app's built-in default) or a `${VAR}` reference resolved from `.env`. |
| `password` | A literal password or a `${VAR}` reference resolved from `.env`. When it points at a generated secret, fjord generates 20 unambiguous letters and digits (no `0`/`O`/`1`/`l`/`I`) so a person can type it. |
| `note` | Optional note shown with the login (for example, where the app writes a token or how first-run sign-in works). |

---

### 2.7 `provides.names` (Names and HTTPS)

An app that gives other stacks HTTPS names (such as `radarr.apps.lan` or `radarr.example.com`, using either its own local certificate authority or public ACME certificates) declares `x-fjord.provides.names`:

```yaml
x-fjord:
  provides:
    names:
      port: 8443
      key: ${RP_PAIRING_KEY}
      setup_token: ${RP_SETUP_TOKEN}
      client_url: ${RP_PAIRING_URL}
      client_id: ${RP_PAIRING_ID}
      client_name: ${RP_PAIRING_NAME}
```

| Field | Required | Description |
| :--- | :--- | :--- |
| `port` | Yes | Container port of the provider's HTTPS management API and setup UI (`1`–`65535`). |
| `key` | Yes | `${VAR}` holding the bearer key the client authenticates with. Must be a required `secret` variable (`optional` not `true`) so the client generates it at install; the provider registers it on first start. |
| `setup_token` | No | `${VAR}` holding the one-time token opened as `#token=<value>` on the provider's first-run setup page until setup completes. When declared, its variable in `variables` MUST also be a required `secret` (`optional` not `true`) so the client generates it at install. |
| `client_url` | No | `${VAR}` filled with the URL the client itself was opened at when installing the provider, so the provider can show a link back to it. |
| `client_id` | No | `${VAR}` filled with the client's permanent instance ID, so a provider shared by several clients tells them apart. |
| `client_name` | No | `${VAR}` filled with the client's display name (for example `"fjord on myhost"`). |

#### Pairing and reachability

- **Client-owned variables**: Every `${VAR}` referenced in `provides.names` is owned by the client rather than prompted in the install wizard. At install, the client generates `key` and `setup_token`, fills `client_url`, `client_id`, and `client_name`, and omits `key` and `setup_token` from user-facing "generated secrets" notices (offering a setup link with `#token=<value>` instead while `setup.complete` is `false`).
- **Reaching `port`**: When the provider has its own reachable network address, the client connects to `https://<address>:<published_or_container_port>`; when published on the host's bridge, a daemon on the same host connects to `https://<container_bridge_ip>:<port>` while browsers open the host's published port.
- **Linking an external provider**: A client that did not install the provider can pair with one running elsewhere via a one-time link from the provider (`https://<provider>/link#code=XXXX-XXXX`). The client sends `POST /api/v1/pair` (unauthenticated) with `{code, client: {id, name, url}}` and expects `201 Created` returning `{key, domain, proxyName, needed, fingerprint, rootUrl}`.

#### Certificate pinning

1. Before first-run setup completes (`setup.complete: false`), the provider may serve a bootstrap self-signed certificate; initial calls are not TLS-verified.
2. Once `GET /api/v1/status` reports `setup.complete: true` with non-empty `domain` and `proxyName`, the client calls `GET /api/v1/trust`. When `needed` is `true`, the client fetches the PEM root certificate at `rootUrl`, verifies its SHA-256 digest against `fingerprint`, and pins it with `proxyName` as TLS `ServerName` for every later call. When `needed` is `false` (public certificates), the client verifies against system roots with `proxyName` as `ServerName`.
3. If TLS verification later fails on an installed provider, the client checks whether the provider switched to public certificates for the same `proxyName`, moved to a new `proxyName` (re-pinning its new root), or reset to `setup.complete: false` (dropping the pin). Deleting the provider stack removes its saved pin.

#### Provider API (`/api/v1`)

Any app serving these JSON endpoints over HTTPS on `port` can act as a names provider (see fjord's [names-provider.md](https://github.com/daemonless/fjord/blob/main/docs/names-provider.md)). Authenticated calls send `Authorization: Bearer <key>`. Errors return 4xx/5xx with `{"error": "..."}`; `401` marks the client disconnected while leaving existing names working.

| Endpoint | Auth | Contract |
| :--- | :--- | :--- |
| `GET /api/v1/status` | Bearer | Returns `{setup: {complete}, domain, proxyName, trustUrl}`. `domain` is the suffix appended to labels (`apps.lan`); `trustUrl` is where devices install the root CA when private. |
| `GET /api/v1/trust` | Public | Returns `{needed, fingerprint, rootUrl}` (`rootUrl` serves the PEM root certificate, e.g. `/trust/root.crt`). |
| `POST /api/v1/pair` | Public | Redeems `{code, client: {id, name, url}}`; returns `201 Created` with `{key, domain, proxyName, needed, fingerprint, rootUrl}`. |
| `PUT /api/v1/me` | Bearer | Optional (`404`/`405` ignored). Sends `{id, name, url}` whenever the client's display name or URL changes. |
| `GET /api/v1/probe` | Bearer | Query `address` and `port`; returns `{reachable, https, untrustedCert, self}`. Clients probe before creating a name (trying the host's other IPv4 addresses if needed) and refuse when `reachable` is `false` or `self` is `true` (loop against the provider's own listener). |
| `GET /api/v1/hosts` | Bearer | Returns `{"hosts": [...]}`. Each host has `{id, name, extraNames, url, names, target: {address, port, https, acceptUntrusted}, access, trustedNetworks, ref, ownOrigin, icon}`. Clients identify their own hosts by `ref` (`<client>:<instance_id>:<stack>`, or `<client>:<instance_id>:<stack>/<service>`), treat other hosts' labels as taken, and skip offering names for targets already covered by a hand-made host (`ref` empty). |
| `POST /api/v1/hosts` | Bearer | Body `{name, target, access: "home", ref}`, plus `ownOrigin: true` only when [`info.own_origin`](#21-info-application-metadata) is `true`. Returns `201 Created` with the host, or `409 Conflict` with the existing host if `ref` already exists. |
| `PUT /api/v1/hosts/{id}` | Bearer | Replaces editable fields (`{name, extraNames, target, access, trustedNetworks, ref}`, plus `ownOrigin: true` when set; read-only fields `id`, `url`, `names`, and `icon` are omitted). Used on rename and when a stack's address or published `web_port` changes. |
| `PUT /api/v1/hosts/{id}/icon` | Bearer | Optional (`404`/`405` ignored). Raw SVG, PNG, WebP, or JPEG body (at most 256 KB); sets `icon` on the host to `"<sha256[:16]>.<ext>"`. Clients re-send only when the 16-hex-char prefix differs. |
| `DELETE /api/v1/hosts/{id}` | Bearer | Removes the host entry (on explicit removal or stack teardown). |

---

### 2.8 FreeBSD Jail Annotations

Jail parameters a service needs go in its `annotations:` block. ocijail passes them to `jail_set(2)`; on AppJail the bundle's jail template carries the same parameters.

| Annotation | Grants | Used by |
| :--- | :--- | :--- |
| `org.freebsd.jail.allow.mlock` | Locking memory pages. | .NET apps (Sonarr, Radarr, Jellyfin). |
| `org.freebsd.jail.allow.sysvipc` | System V IPC. | PostgreSQL shared memory. |
| `org.freebsd.jail.allow.raw_sockets` | Raw sockets. | Ping and other network diagnostics. |
| `org.freebsd.jail.vnet` | `new`: a VNET jail with its own network stack. | Apps that manage their own interfaces (a WireGuard client). |

---

### 2.9 `host` (Proposed)

Not implemented by any client yet. Proposed host preparation before install:

| Field | Type | Description |
| :--- | :--- | :--- |
| `vnet_required` | boolean | The service must run in its own VNET jail. |
| `vnet_bridge` | string | A variable reference (`${NETWORK_IFACE}`) naming the host bridge, with a `network_interface` variable to pick it. |
| `devfs_rules` | list | *(Superseded by [`hardware`](#212-hardware-hardware-passthrough-hints).)* Raw host devfs rules are not portable across engines or OSes. |
| `min_freebsd_version` | string | The oldest FreeBSD release the app runs on (`"15.0"`). |

With them, two proposed additions to [`variables`](#22-variables-install-prompts): a `network_interface` type (pick a host interface or bridge), and `zfs_properties` on a `zfs_dataset` (`recordsize`, `compression`) for tuning per-app ZFS datasets.

---

### 2.10 `appjail` (The AppJail Bundle)

The same app for [AppJail](https://appjail.readthedocs.io/), rendered by the catalog (daemonless's dbuild) from the image's own metadata, and run as-is by `appjail-director`. Every field is a whole file, as text:

| Field | Written as | Description |
| :--- | :--- | :--- |
| `director` | `appjail-director.yml` | The project: one AppJail service per compose service. |
| `makejail` | `Makejail` | The build recipe the director file refers to. |
| `template_conf` | `template.conf` | The jail parameters (the annotations' AppJail form). |
| `env_defaults` | `.env` | The variables with their defaults. The client fills them from the same answers as the compose. |
| `extras` | under their own names | Further files, such as a sidecar's own template. |

A manifest without `appjail` cannot be installed on AppJail. A client that does not run AppJail ignores the block.

---

### 2.11 `requires` (Host Capabilities)

Top-level `x-fjord.requires` declares host capabilities that MUST be present before an app can be installed. The catalog builder copies the deduplicated list into both `x-fjord.requires` and the app's `catalog.json` entry so clients can filter or gate apps before fetching a manifest:

```yaml
x-fjord:
  requires:
    - linuxulator
```

| Token | Meaning |
| :--- | :--- |
| `linuxulator` | Host supports running Linux ABI binaries/containers on FreeBSD (Linux compatibility layer). |
| `gpu` | Host has a usable GPU passthrough lane for the app. |
| `gpu-cuda` | Host provides NVIDIA CUDA passthrough (`/dev/nvidia*` and matching CUDA userland / CDI). |

Clients that do not recognize or cannot satisfy a listed `requires` token MUST treat the app as unavailable (or refuse install in pre-flight) rather than installing an app that cannot run.

**Compatibility rule for required hardware**: when an app declares [`hardware.gpu.mode: required`](#212-hardware-hardware-passthrough-hints), it MUST also list the matching token in `requires` (`gpu` or `gpu-cuda`). Older catalog readers that ignore `hardware` still enforce `requires` and avoid installing an app that cannot work.

---

### 2.12 `hardware` (Hardware Passthrough Hints)

OS- and engine-agnostic declaration of optional or required host hardware access. `hardware.gpu` is implemented in fjord 0.6 and `fjord-catalog`; future `audio` (USB/OSS) or `serial` (Zigbee/Z-Wave dongles) hints remain proposed under the same block.

**Keep device paths out of `compose.yaml`**: catalog manifests MUST NOT hardcode host `devices:` entries in `compose.yaml` or edit global `/etc/devfs.rules`. Hardcoded device paths break portability across FreeBSD and Linux, and strict catalog consumers (such as FreeCORE) reject manifests that declare raw `devices:`. Instead, the manifest declares intent in `x-fjord.hardware` and each client translates it at install/start time for its own engine.

```yaml
x-fjord:
  hardware:
    gpu:
      mode: optional          # "optional" (default) | "required"
      api: [openvino, opencl] # subset of: vaapi, opencl, openvino, vulkan, cuda
      vendors: [intel]        # optional allowlist: intel, amd, nvidia
      reason: "Hardware-accelerated OpenVINO inference"
      env:                    # optional env vars injected only when GPU is enabled
        LIBVA_DRIVER_NAME: "iHD"
      hint: "Enable OpenVINO GPU in BirdNET-Go under Settings -> BirdNET Model."
      services: [birdnet-go]  # optional; defaults to the primary/sole service
```

| Field | Required | Description |
| :--- | :--- | :--- |
| `mode` | No | `optional` (default) or `required`. Optional apps install and run on CPU when no matching GPU is present (or when the GPU is passed through to a VM). Required apps MUST also declare a matching [`requires`](#211-requires-host-capabilities) token. |
| `api` | No | List of GPU APIs the app can use: `vaapi`, `opencl`, `openvino`, `vulkan`, `cuda`. Tells the client what kind of access to provision (DRM render nodes vs `/dev/nvidia*` + CUDA userland) and lets hosts match against what they support. |
| `vendors` | No | Optional list of supported GPU vendors (`intel`, `amd`, `nvidia`, case-insensitive). When set, hosts with a different GPU vendor show a mismatch message and fall back to CPU for `optional` apps or refuse install for `required` apps. |
| `reason` | No | Short human-readable explanation shown beside the install/settings GPU toggle. |
| `env` | No | Map of environment variables injected into the target service's `environment:` when GPU passthrough is enabled, and removed cleanly when toggled off. |
| `hint` | No | Short UI note for apps whose GPU setting lives in their own web UI or database rather than an environment variable (for example Jellyfin VA-API). |
| `services` | No | In a multi-service `stack`, the compose service names that receive GPU access. When omitted, applies to the primary/sole service (document order). |

#### Host translation rules

Clients implementing `hardware.gpu` SHOULD follow four host safety rules:

1. **Per-container isolation only (never edit `/etc/devfs.rules`)**: On FreeBSD, translate `hardware.gpu` to per-container `devices:` in Podman/`ocijail` (which already mounts an isolated devfs per container) or per-jail dynamic `DEVICE` / `appjail devfs` rules in AppJail. Never mutate global `/etc/devfs.rules`.
2. **Render nodes and least-privilege GIDs**: For DRM-based APIs (`vaapi`, `opencl`, `openvino`, `vulkan`), expose render nodes only (`/dev/dri/renderD*` on Linux, or the backing `/dev/drm/<N>` node on FreeBSD Podman because `/dev/dri/renderD*` is a symlink to `../drm/<N>`), never `card0`. Keep `0660` permissions with the host `video`/`render` GID (GID `44` on FreeBSD) via `group_add` / `VIDEO_GID` rather than `0666`. For `cuda`, use the host's NVIDIA/CDI plumbing.
3. **Never auto-install kernel drivers**: Clients MUST NOT automatically install kernel modules (such as `drm-*-kmod` or firmware packages). Detect whether the host GPU is ready and leave driver installation to the administrator.
4. **Declarative and reversible**: Resolve host device nodes at start time so moving a stack or passing a host GPU through to a VM degrades cleanly to CPU for `optional` apps, and toggling GPU off removes every injected device rule and `hardware.gpu.env` variable.

### 2.13 `health` and `resources`

- **`health`**: Optional structured readiness probe derived from the image's integration test config (`{type: "http" | "tcp", port, path, https, startup_seconds}`). Lets consumers (such as FreeCORE and Sylve) probe service readiness without adding runtime-specific `services.<svc>.healthcheck:` keys to Compose.
- **`resources`**: Optional resource hints (`min_memory`, `recommended_memory`, `min_cpus`, `shm_size`) for pre-install host checks and hypervisor limit forms (such as FreeBSD `rctl`).

---

## 3. Catalog Distribution

A catalog is static files (`catalog.json`, `manifests/<id>.yaml`, `icons/`) served over HTTPS at a base URL. When a host publishes one or more catalogs under subdirectories, the catalog builder also writes `sources.json` at the root as an index:

```json title="sources.json"
[
  { "name": "daemonless", "catalog": "daemonless/catalog.json", "apps": 122 }
]
```

Clients are configured with each catalog's base URL (for example `https://catalog.daemonless.io/v1/daemonless`) and fetch `catalog.json` relative to it. `manifest_url` and relative `icon` paths resolve against the directory `catalog.json` is in:

```json title="daemonless/catalog.json"
{
  "catalog_name": "Daemonless",
  "fjord_version": "0.1",
  "maintainer": "https://daemonless.io",
  "icon": "icons/catalog.svg",
  "os": ["freebsd"],
  "generated": "2026-11-04T19:00:00Z",
  "apps": [
    {
      "id": "immich",
      "name": "Immich",
      "description": "High performance self-hosted photo and video management solution.",
      "category": "Photos & Media",
      "class": "stack",
      "icon": "icons/immich.svg",
      "upstream_url": "https://github.com/immich-app/immich",
      "web_url": "https://immich.app/",
      "image": "ghcr.io/daemonless/immich-server",
      "manifest_url": "manifests/immich.yaml",
      "manifest_sha256": "84a583993d53856b...",
      "version": "v3.3.5",
      "architectures": ["amd64"],
      "variants": [],
      "parts": [
        {
          "id": "immich-server",
          "name": "Immich Server",
          "image": "ghcr.io/daemonless/immich-server"
        }
      ]
    },
    {
      "id": "radarr",
      "name": "Radarr",
      "description": "Automated movie collection manager.",
      "category": "Media Management",
      "class": "service",
      "icon": "icons/radarr.svg",
      "upstream_url": "https://github.com/Radarr/Radarr",
      "web_url": "https://radarr.video/",
      "image": "ghcr.io/daemonless/radarr",
      "manifest_url": "manifests/radarr.yaml",
      "version": "6.4.4.10685",
      "architectures": ["amd64"],
      "variants": [
        {
          "id": "latest",
          "label": "Latest",
          "default": true,
          "image": "ghcr.io/daemonless/radarr:latest",
          "version": "6.4.4.10685"
        }
      ]
    }
  ]
}
```

| Catalog field | Description |
| :--- | :--- |
| `catalog_name` | Shown in the store. |
| `fjord_version` | The format version, `"0.1"`. |
| `kind` | Optional catalog kind: `"apps"` (default when omitted) or `"bases"` (curated base OS images for persistent jails and containers). |
| `maintainer` | Who publishes it. |
| `icon` | The catalog's own icon, relative. |
| `os` | The target operating systems for entries in this catalog in OCI spelling (`["freebsd"]`, `["linux"]`), unless an entry sets its own `os`. A client hides entries whose OS cannot run on the host. |
| `generated` | When it was built (RFC 3339, UTC). |
| `apps` | One entry per installable app: the manifest's `info`, plus `image` (without a tag), `manifest_url`, optional `manifest_sha256` (lowercase 64-hex SHA-256 of the manifest YAML), optional `service_count` (count of services in the default compose), optional `license` (SPDX identifier), optional `repository_url`, optional `tags` (lowercase discovery tags), `architectures` (in Go/OCI spelling: `amd64`, `arm64`), `variants` (with each `image`, `version` and optional `aliases`; `[]` for stacks that span multiple images), optional `os`, optional `requires` (host capability tokens), optional `min_catalog_version` (minimum `major.minor` catalog schema version required by the entry, omitted for `"0.1"`; clients hide entries above their supported version), optional `hardware` summary (`gpu.mode`, `gpu.api`, `gpu.vendors`, `gpu.reason`), and for `class: stack` entries, `parts` (`[{id, name, image}]`, untagged) listing the sibling `class: part` component images the stack runs. |
| `bases` | Present on `kind: "bases"` catalogs (for example `bases-freebsd` and `bases-linux`). Each entry describes a curated base OS image repository (`id`, `name`, `group`, `repo`, `description`, `recommended`, `default_tag`, `tags` pre-resolved from the registry at catalog build time, `os`, optional `architectures`, optional `init` (`"rcd"`, `"exec"`, or `"none"`), optional `shell`, and `keep_alive` when the container needs a keep-alive command instead of an init system). |

Two additional catalog fields are proposed but not implemented yet: top-level `catalog_version` (a release version of the catalog's content, separate from the wire format's `fjord_version`) and per-app `updated` (RFC 3339 timestamp of when that app's entry last changed).

A catalog MAY also publish a sibling Sigstore bundle (`catalog.json.sigstore.json`, and `catalogs.json.sigstore.json` for a hub directory) produced by `cosign sign-blob --bundle`. Combined with per-app `manifest_sha256`, consumers can verify both the catalog index and every fetched manifest without requiring private keys; unsigned third-party catalogs remain valid.

A client SHOULD refresh a catalog on its own, on a schedule (fjord: every 6 hours by default, set in Settings), and show when it last did. A catalog read only when someone clicks a button goes stale without anyone noticing. App catalogs (`kind: "apps"`) leave out base images (published separately under `kind: "bases"`), `class: cli` tools, and `class: part` component images (which appear inside their stack's `parts` list instead).

---

## 4. Execution, UI & Lifecycle Contract

### 4.1 Install

1. **Resolve**: read the catalog entry and fetch its manifest.
2. **Choices**: apply the picked answer to each [choice](#25-choices-questions-at-install): add and drop services, set variables, collect the asks.
3. **App data**: pick the app data location. Relative `zfs_dataset` defaults resolve under it, in the stack's own folder; [path placeholders](#path-placeholders) expand.
4. **Secrets**: reuse the secrets of kept app data; generate every required secret still empty ([rules](#secrets)).
5. **Pre-flight**: refuse before changing anything if `x-fjord.min_catalog_version` exceeds what the client supports, a declared [`requires`](#211-requires-host-capabilities) host capability is missing or unrecognized (fail closed), a port or address is taken, or an image's chosen tag has no build for the host's architecture (every service's, not only the main image's). Nothing is written until it passes.
6. **Folders &amp; datasets**: create the stack's ZFS child dataset when the App Data location is a ZFS dataset mountpoint (else a plain directory), create its `zfs_dataset` subfolders, and apply `host_permissions` safely without traversing symlinks.
7. **Networks**: put each service where [`networking`](#24-networking-and-hostnames-stacks) says; set [`hostnames`](#24-networking-and-hostnames-stacks) variables to service names.
8. **`.env`**: write every value beside the compose, keeping `${VAR}` placeholders in `compose.yaml`.
9. **Run**: hand it to the engine (`podman-compose` or, with the [bundle](#210-appjail-the-appjail-bundle), `appjail-director`), verify the containers stay up, and if a name was requested, probe and register it with the [names provider](#27-providesnames-names-and-https) in the daemon (filling [`info.name_env`](#21-info-application-metadata), passing those variables to the service, and recreating it if declared). When a running stack's address or published `web_port` later moves, the daemon updates its target on the provider.

### 4.2 Teardown

1. **Stop**: stop the services and remove their containers or jails.
2. **Data**: keep the app data unless the user asks to delete it. Deleting data destroys the app's own ZFS dataset and the snapshots the client took for it (including snapshots taken on a dataset shared with other apps, never touching another app's data).
3. **Networks**: remove a stack's private network with the stack.
4. **Names**: remove any host entries registered for the stack on the names provider (and drop the pinned root certificate if the deleted stack was the provider itself).

### 4.3 Update

1. **Say what changes**: per service, the version change in words (patch, minor, major, or a new build of the same version) and the package diff.
2. **Snapshot**: before recreating on a ZFS-backed stack, snapshot the app's dataset (or the dataset its folder lives in), named for the stack. Automatic updates require a snapshot on ZFS-backed stacks; manual updates proceed and note if snapshotting was unavailable.
3. **Pull and recreate**: pull the new image and recreate the service (or update every behind stack in sequence via **Update all**). `.env` stays as it is.
4. **Watch**: check that the service stays up for 30 seconds. If it does not, roll back to the image it ran before.
5. **Roll back** (manual): restore the image digest it ran before, and on request restore the app's data from a snapshot (preserving current data as a kept copy when asked).
6. **Keep up to date** (optional per stack): rebuilds and minor versions are applied in a configurable nightly window once seen for 24 hours; major versions wait for a person. A failed automatic update rolls back immediately and records a failure notice; two automatic failures in a day pause automatic updates on the host.
7. **New variables** (proposed): when a new manifest adds variables, ask for the missing ones before recreating.

### 4.4 History

Clients SHOULD keep a durable per-stack record of lifecycle actions (install, update, roll back, restore, start, stop, delete), who triggered each action (a person or automatic), and its outcome, retained even after the stack is deleted. On-disk storage format is implementation-defined, and captured failure excerpts MUST redact declared secret values and inline URL credentials.
