---
title: "Catalogs & Publishing"
description: "What FJORD catalogs are, how catalog.daemonless.io works across Fjord, Sylve, and FreeCORE, and how to publish your own static HTTPS catalog with two files."
---

# Catalogs &amp; Publishing

A **catalog** is a static set of JSON, YAML, and icon files served over HTTPS. It tells the App Store (and other tools like [Sylve](https://sylve.io) and [FreeCORE](https://freecore.org)) which applications and base OS images exist, which architectures and operating systems they run on, what prompts to show at install time, and where to pull their OCI images.

Because catalogs are plain static files, there is no central server or proprietary backend to run. Everything is cached locally by your client and refreshed on a schedule (every 6 hours by default in `fjord`).

```mermaid
flowchart LR
    Repos["Image &amp; Stack Repos\n(compose.yaml + x-daemonless)"] --> Builder["fjord-catalog\n(static site builder)"]
    Builder --> Static["Static HTTPS Catalog\n(catalog.json, manifests/, icons/)"]
    Static --> Fjord["fjord\n(FreeBSD &amp; Linux)"]
    Static --> Sylve["Sylve\n(FreeBSD Hypervisor)"]
    Static --> FreeCORE["FreeCORE\n(FreeBSD NAS)"]
```

---

## 1. Built-In Catalogs (`catalog.daemonless.io`)

The official Daemonless catalog hub at `https://catalog.daemonless.io/v1/` publishes four focused feeds plus a directory index ([`catalogs.json`](https://catalog.daemonless.io/v1/catalogs.json)):

| Feed | Catalog JSON | Kind | OS | Contents |
| :--- | :--- | :--- | :--- | :--- |
| **Daemonless** | [`daemonless`](https://catalog.daemonless.io/v1/daemonless/catalog.json) | `apps` | FreeBSD (+ multi-OS) | 155+ native FreeBSD OCI apps and multi-service stacks (Podman &amp; AppJail) |
| **LinuxServer** | [`linuxserver`](https://catalog.daemonless.io/v1/linuxserver/catalog.json) | `apps` | Linux | 180+ install-verified LinuxServer.io OCI apps |
| **FreeBSD Bases** | [`bases-freebsd`](https://catalog.daemonless.io/v1/bases-freebsd/catalog.json) | `bases` | FreeBSD | Curated Daemonless and official FreeBSD base OCI images for persistent jails |
| **Linux Bases** | [`bases-linux`](https://catalog.daemonless.io/v1/bases-linux/catalog.json) | `bases` | Linux | Curated Debian, Ubuntu, Alpine, Fedora, AlmaLinux, Rocky, and Arch base images |

### How `fjord` picks defaults for your host

- **On FreeBSD**: `fjord` enables **Daemonless**, **FreeBSD Bases**, and **Linux Bases** out of the box. Turning on **Allow Linux containers** in **Settings -> General** lets you enable Linux catalogs (such as **LinuxServer**) through FreeBSD's Linux compatibility layer.
- **On Linux**: `fjord` enables **LinuxServer**, **Linux Bases**, and multi-OS Daemonless appliances that publish Linux builds.
- **Architecture filtering**: Every catalog entry lists its built architectures (`amd64`, `arm64`), and `fjord` checks the chosen image tag against the registry before installing so an `amd64`-only image is never installed on an `arm64` host by mistake.

### Community catalogs

You can attach any compatible third-party catalog in **Settings -> Catalogs**. For example, the [AppJail Makejails](https://github.com/AppJail-makejails/central/blob/main/fjord.md) project publishes an official FreeBSD AppJail OCI catalog at:

```text
https://appjail-makejails.github.io/central/v1/AppJail
```

---

## 2. What Lives Inside a Catalog

A published catalog directory contains three parts, using relative paths so it can be mirrored or hosted under any domain:

```text
https://catalog.example.org/v1/myapps/
├── catalog.json               # App or base index (names, categories, versions, variants, archs, manifest_sha256)
├── catalog.json.sigstore.json # Optional keyless Sigstore cosign bundle signing catalog.json
├── manifests/
│   ├── radarr.yaml            # Standard compose.yaml + x-fjord metadata block
│   └── immich.yaml            # Multi-service stack compose + choices + networking
└── icons/
    ├── radarr.svg             # Self-hosted icons (at most 64 KB each)
    └── immich.svg
```

- **`catalog.json`** is the fast discovery index downloaded on refresh. It carries titles, categories, descriptions, relative icon and manifest URLs, `manifest_sha256` checksums, CPU architectures, release variants, and upstream versions.
- **`catalog.json.sigstore.json`** (published for all official `catalog.daemonless.io` feeds and `catalogs.json`) is a keyless Sigstore bundle signing `catalog.json`. Combined with `manifest_sha256`, it binds every `manifests/<id>.yaml` back to the GitHub Actions workflow that built it without shipping long-lived private keys.
- **`manifests/<id>.yaml`** is a valid Compose file with one extra top-level `x-fjord:` block. Versions stay in `catalog.json` rather than inside the manifest so manifests stay stable across routine image rebuilds.
- **Base catalogs (`kind: "bases"`)** ship a `bases[]` array with pre-resolved OCI tag lists so the **Create your own** jail/container picker renders instantly without live registry round-trips.

### Verifying official catalog signatures

Every official feed on `catalog.daemonless.io` (plus `v1/catalogs.json`) can be verified offline with [`cosign`](https://docs.sigstore.dev/cosign/system_config/installation/), pinning both the reusable `fjord-catalog` builder workflow and the `daemonless/daemonless` caller repository:

```sh
fetch https://catalog.daemonless.io/v1/daemonless/catalog.json
fetch https://catalog.daemonless.io/v1/daemonless/catalog.json.sigstore.json

cosign verify-blob \
  --bundle catalog.json.sigstore.json \
  --certificate-identity https://github.com/daemonless/fjord-catalog/.github/workflows/build.yml@refs/heads/main \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --certificate-github-workflow-repository daemonless/daemonless \
  catalog.json
```

Once `catalog.json` is verified, compare each fetched `manifests/<id>.yaml` against its `manifest_sha256` field in `catalog.json`. Unsigned third-party catalogs remain fully supported.

See the [FJORD Specification](spec.md#3-catalog-distribution) for the full wire format and JSON schemas.

---

## 3. Managing Catalogs in `fjord`

Open **Settings -> Catalogs** to manage which feeds appear in your App Store:

- **Add a catalog**: Paste any catalog base URL (or browse the directory) to mix private, homelab, or community recipes into the store. Entries are badged by source when multiple catalogs offer the same app.
- **Reorder priority**: Drag catalogs in **Settings -> Catalogs** to choose which source wins by default when you install from the CLI (`fjord install <app>`).
- **Refresh schedule**: `fjordd` refreshes enabled catalogs every 6 hours automatically. Trigger an immediate refresh in **Settings -> Catalogs** or from the CLI:

```sh
fjord catalog refresh
```

- **Offline resilience**: `fjordd` caches every fetched catalog, manifest, and icon locally under `/var/db/fjord/catalog/`. Already-installed stacks run entirely from their local `/var/db/fjord/stacks/<name>/` files and keep working even if every catalog URL is unreachable.

---

## 4. Publish Your Own Catalog (Two Files, No Fork)

Anyone can publish a private or community FJORD catalog from their own container repositories using [`daemonless/fjord-catalog`](https://github.com/daemonless/fjord-catalog) and GitHub Pages with two files and no fork:

```text
my-catalog/
├── sources.yaml                    # What org or repos to scan, plus branding
└── .github/workflows/catalog.yml   # Calls the reusable fjord-catalog workflow
```

### 1. Define `sources.yaml`

```yaml title="sources.yaml"
catalog:
  name: "My Apps"
  maintainer: "https://example.org"
  icon: "icon.svg"                  # Optional: place icon.svg beside sources.yaml

sources:
  - name: myapps                    # Published at /v1/myapps/
    provider: daemonless-github     # Lists the org and shallow-clones matching repos
    org: my-github-org
    os: [freebsd]
    exclude: "^(base|\\.github)$"   # Regex filter over repo names (include: also works)
```

### 2. Add the GitHub Actions workflow

```yaml title=".github/workflows/catalog.yml"
on:
  schedule:
    - cron: "0 */6 * * *"
  workflow_dispatch:

permissions:
  contents: read
  pages: write
  id-token: write

jobs:
  catalog:
    uses: daemonless/fjord-catalog/.github/workflows/build.yml@v1
    with:
      sign: true   # Optional: publish keyless Sigstore .sigstore.json bundles
```

Enable **Settings -> Pages -> Source: GitHub Actions** on the repository, run the workflow, and add `https://<you>.github.io/<repo>/v1/myapps` in **Settings -> Catalogs**. The reusable workflow runs `--strict` schema validation, verifies OCI image tags exist (`verify-tags: true`), and enforces a deletion ratchet (`max-drop-percent: 10`) automatically.

### Running outside GitHub Actions (Forgejo, Woodpecker, or cron)

If you host repositories on Forgejo, Gitea, or GitLab, run the prebuilt multi-arch builder container image (`ghcr.io/daemonless/fjord-catalog:v1`, which bundles `fjord-catalog`, Python, and `dbuild`) directly in your CI pipeline:

```sh
podman run --rm -v "$PWD:/work" ghcr.io/daemonless/fjord-catalog:v1 \
  --strict --verify-tags --sources /work/sources.yaml --repos-dir /work/repos --out /work/out/v1
```

For `from_containerfile: true` sources hosted outside GitHub, set `registry:` on the source in `sources.yaml` (for example `registry: registry.example.com/team`). Pass `--overrides-dir` (or `overrides-dir` in `build.yml`) to overlay local `*.yaml` overrides without forking `fjord-catalog`.

### Testing a catalog locally

You can build and preview a catalog straight from local repositories without pushing to GitHub:

```sh
git clone https://github.com/daemonless/fjord-catalog
cd fjord-catalog
go run . --strict --sources /path/to/sources.yaml --repos-dir /path/to/repos --out ./out
python3 -m http.server -d ./out/myapps 8099
```

Point `fjord` at `http://<host>:8099` in **Settings -> Catalogs** to test your manifests live in the install wizard. You can also validate any `sources.yaml`, individual manifest, `catalog.json`, or built catalog directory offline before publishing:

```sh
go run . validate /path/to/sources.yaml ./out
```
