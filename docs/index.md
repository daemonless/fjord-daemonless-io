---
title: "Native Container & Jail App Management for FreeBSD and Linux"
description: "fjord deploys and manages OCI container and jail stacks on FreeBSD (Podman and AppJail) and Linux (Podman) from plain compose.yaml and .env files on disk, with per-app ZFS datasets, restore points, and SBOM update diffs."
hide:
  - navigation
  - toc
---

<div class="hero">
  <div class="hero-content">
    <div class="hero-logo">
      <img class="no-glb" src="img/fjord-logo.svg" alt="fjord Logo">
    </div>
    <h1>fjord</h1>
    <p class="hero-subtitle">Run FreeBSD containers and jails from plain Compose files</p>
    <p class="hero-tagline">Install 155+ native FreeBSD apps (Podman &amp; AppJail), 180+ Linux apps, and persistent OS jails with per-app ZFS datasets, restore points, SBOM package diffs, and real LAN addresses.</p>
    <div class="hero-buttons">
      <a href="install/" class="md-button md-button--primary">Get Started</a>
      <a href="quickstart/" class="md-button">First Steps</a>
      <a href="demo/" target="_blank" rel="noopener" class="md-button">Try Live Demo</a>
      <a href="catalogs/" class="md-button">Explore Catalogs</a>
    </div>
  </div>
  <div class="window-frame">
    <div class="window-header">
      <span class="window-dot red"></span>
      <span class="window-dot yellow"></span>
      <span class="window-dot green"></span>
      <span class="window-title">fjord</span>
      <a href="demo/" target="_blank" rel="noopener" class="window-badge">
        <svg xmlns="http://www.w3.org/2000/svg" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>
        Open Live Demo
      </a>
    </div>
    <div class="fj-demo" role="img" aria-label="fjord: installing Radarr from the App Store, saving a ZFS restore point on Vikunja, and updating Zensical with its package diff">
      <video class="fj-demo-dark" muted loop playsinline preload="metadata" poster="img/demo/fjord-demo-dark.jpg">
        <source src="img/demo/fjord-demo-dark.webm" type="video/webm">
        <source src="img/demo/fjord-demo-dark.mp4" type="video/mp4">
      </video>
      <video class="fj-demo-light" muted loop playsinline preload="metadata" poster="img/demo/fjord-demo-light.jpg">
        <source src="img/demo/fjord-demo-light.webm" type="video/webm">
        <source src="img/demo/fjord-demo-light.mp4" type="video/mp4">
      </video>
    </div>
  </div>
</div>

<div class="fj-section interface-showcase" id="interface-tour">
  <h2>What Running Apps Looks Like</h2>
  <p class="section-desc">Browse verified catalogs, install with sensible defaults, inspect package-level SBOM diffs before updating, and roll back ZFS datasets in one click.</p>
</div>

=== ":material-apps: App Store"

    <div class="window-frame">
      <div class="window-header">
        <span class="window-dot red"></span>
        <span class="window-dot yellow"></span>
        <span class="window-dot green"></span>
        <span class="window-title">fjord: app store</span>
        <span class="window-badge">
          <svg xmlns="http://www.w3.org/2000/svg" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m21 21-6-6m6 6v-4.8m0 4.8h-4.8"/><path d="M3 16.2V21m0 0h4.8M3 21l6-6"/><path d="M21 7.8V3m0 0h-4.8M21 3l-6 6"/><path d="M3 7.8V3m0 0h4.8M3 3l6 6"/></svg>
          Click to Zoom
        </span>
      </div>
      <a href="img/store-dark.png" class="glightbox" data-gallery="fjord-dark">
        <img src="img/store-dark.png#only-dark" alt="The App Store filtering verified FreeBSD and Linux applications by category" loading="lazy">
      </a>
      <a href="img/store-light.png" class="glightbox" data-gallery="fjord-light">
        <img src="img/store-light.png#only-light" alt="The App Store filtering verified FreeBSD and Linux applications by category" loading="lazy">
      </a>
    </div>

    <div class="showcase-feature-strip">
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/></svg>
          Filtered to Your Host
        </h4>
        <p>Shows 155+ native FreeBSD apps on FreeBSD and 180+ tested apps on Linux, hiding images not built for your CPU architecture.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="16 3 21 3 21 8"/><line x1="4" y1="20" x2="21" y2="3"/><polyline points="21 16 21 21 16 21"/><line x1="15" y1="15" x2="21" y2="21"/><line x1="4" y1="4" x2="9" y2="9"/></svg>
          Multi-Service Stacks
        </h4>
        <p>Apps like Immich, Nextcloud, and Kaneo bundle their database and cache on a private network while putting only the web UI on your LAN.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg>
          Community &amp; Private Catalogs
        </h4>
        <p>Attach community catalogs like <a href="https://github.com/AppJail-makejails/central/blob/main/fjord.md">AppJail Makejails</a> or any private HTTPS catalog URL in Settings to mix recipes into the store.</p>
      </div>
    </div>

=== ":material-auto-fix: Install Wizard"

    <div class="window-frame">
      <div class="window-header">
        <span class="window-dot red"></span>
        <span class="window-dot yellow"></span>
        <span class="window-dot green"></span>
        <span class="window-title">fjord: install wizard</span>
        <span class="window-badge">
          <svg xmlns="http://www.w3.org/2000/svg" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m21 21-6-6m6 6v-4.8m0 4.8h-4.8"/><path d="M3 16.2V21m0 0h4.8M3 21l6-6"/><path d="M21 7.8V3m0 0h-4.8M21 3l-6 6"/><path d="M3 7.8V3m0 0h4.8M3 3l6 6"/></svg>
          Click to Zoom
        </span>
      </div>
      <a href="img/install-wizard-dark.png" class="glightbox" data-gallery="fjord-dark">
        <img src="img/install-wizard-dark.png#only-dark" alt="The install wizard showing choices, HTTPS naming, and storage defaults" loading="lazy">
      </a>
      <a href="img/install-wizard-light.png" class="glightbox" data-gallery="fjord-light">
        <img src="img/install-wizard-light.png#only-light" alt="The install wizard showing choices, HTTPS naming, and storage defaults" loading="lazy">
      </a>
    </div>

    <div class="showcase-feature-strip">
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
          Port &amp; IP Pre-Flights
        </h4>
        <p>Probes published ports and LAN addresses before writing anything; if a default port is held, the wizard picks a free one and names what holds it.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"/></svg>
          Choices &amp; Folder Sets
        </h4>
        <p>Pick SQLite or PostgreSQL, assign an HTTPS name, and attach shared media Folder Sets while keeping advanced engine and network tweaks folded away.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
          Release Channels
        </h4>
        <p>Choose upstream releases (<code>latest</code>), FreeBSD Quarterly (<code>pkg</code>), or FreeBSD Latest (<code>pkg-latest</code>) with download size shown up front.</p>
      </div>
    </div>

=== ":material-history: ZFS Restore Points"

    <div class="window-frame">
      <div class="window-header">
        <span class="window-dot red"></span>
        <span class="window-dot yellow"></span>
        <span class="window-dot green"></span>
        <span class="window-title">fjord: restore points &amp; history</span>
        <span class="window-badge">
          <svg xmlns="http://www.w3.org/2000/svg" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m21 21-6-6m6 6v-4.8m0 4.8h-4.8"/><path d="M3 16.2V21m0 0h4.8M3 21l6-6"/><path d="M21 7.8V3m0 0h-4.8M21 3l-6 6"/><path d="M3 7.8V3m0 0h4.8M3 3l6 6"/></svg>
          Click to Zoom
        </span>
      </div>
      <a href="img/restore-points-dark.png" class="glightbox" data-gallery="fjord-dark">
        <img src="img/restore-points-dark.png#only-dark" alt="Per-stack ZFS restore points and durable action history" loading="lazy">
      </a>
      <a href="img/restore-points-light.png" class="glightbox" data-gallery="fjord-light">
        <img src="img/restore-points-light.png#only-light" alt="Per-stack ZFS restore points and durable action history" loading="lazy">
      </a>
    </div>

    <div class="showcase-feature-strip">
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><ellipse cx="12" cy="5" rx="9" ry="3"/><path d="M21 12c0 1.66-4 3-9 3s-9-1.34-9-3"/><path d="M3 5v14c0 1.66 4 3 9 3s9-1.34 9-3V5"/></svg>
          One Dataset per App
        </h4>
        <p>New installs on ZFS automatically create their own child dataset (<code>zroot/containers/&lt;app&gt;</code>), and existing plain-folder apps migrate in one click.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="1 4 1 10 7 10"/><path d="M3.51 15a9 9 0 1 0 2.13-9.36L1 10"/></svg>
          App &amp; Data Rollback
        </h4>
        <p>Pre-update, scheduled daily, and manual snapshots let you roll back the image alone or both the image and ZFS dataset while keeping current data aside.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
          Redacted Failure Excerpts
        </h4>
        <p>Every install, update, restore, and unattended failure is logged in History with secret-redacted error excerpts.</p>
      </div>
    </div>

=== ":material-update: SBOM Update Diffs"

    <div class="window-frame">
      <div class="window-header">
        <span class="window-dot red"></span>
        <span class="window-dot yellow"></span>
        <span class="window-dot green"></span>
        <span class="window-title">fjord: update diff</span>
        <span class="window-badge">
          <svg xmlns="http://www.w3.org/2000/svg" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m21 21-6-6m6 6v-4.8m0 4.8h-4.8"/><path d="M3 16.2V21m0 0h4.8M3 21l6-6"/><path d="M21 7.8V3m0 0h-4.8M21 3l-6 6"/><path d="M3 7.8V3m0 0h4.8M3 3l6 6"/></svg>
          Click to Zoom
        </span>
      </div>
      <a href="img/update-dark.png" class="glightbox" data-gallery="fjord-dark">
        <img src="img/update-dark.png#only-dark" alt="The Update panel showing version bump and SBOM package diffs before updating" loading="lazy">
      </a>
      <a href="img/update-light.png" class="glightbox" data-gallery="fjord-light">
        <img src="img/update-light.png#only-light" alt="The Update panel showing version bump and SBOM package diffs before updating" loading="lazy">
      </a>
    </div>

    <div class="showcase-feature-strip">
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
          Package-Level SBOM Diffs
        </h4>
        <p>See exact FreeBSD and OS package changes inside rebuilt images before clicking Update or Update all.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
          30-Second Stay-Up Watch
        </h4>
        <p>Updates run inside <code>fjordd</code> even if you close your browser, watching new containers stay healthy before clearing the update badge.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>
          Safe Nightly Auto-Updates
        </h4>
        <p>Opt in per stack to apply rebuilds and minor versions overnight with automatic ZFS snapshot rollback on failure, holding major database jumps for you.</p>
      </div>
    </div>

=== ":material-layers: Stack Page &amp; System"

    <div class="window-frame">
      <div class="window-header">
        <span class="window-dot red"></span>
        <span class="window-dot yellow"></span>
        <span class="window-dot green"></span>
        <span class="window-title">fjord: system checks</span>
        <span class="window-badge">
          <svg xmlns="http://www.w3.org/2000/svg" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m21 21-6-6m6 6v-4.8m0 4.8h-4.8"/><path d="M3 16.2V21m0 0h4.8M3 21l6-6"/><path d="M21 7.8V3m0 0h-4.8M21 3l-6 6"/><path d="M3 7.8V3m0 0h4.8M3 3l6 6"/></svg>
          Click to Zoom
        </span>
      </div>
      <a href="img/system-dark.png" class="glightbox" data-gallery="fjord-dark">
        <img src="img/system-dark.png#only-dark" alt="System diagnostics: Checks, Cleanup, and History tabs" loading="lazy">
      </a>
      <a href="img/system-light.png" class="glightbox" data-gallery="fjord-light">
        <img src="img/system-light.png#only-light" alt="System diagnostics: Checks, Cleanup, and History tabs" loading="lazy">
      </a>
    </div>

    <div class="showcase-feature-strip">
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg>
          Honest Host Checks
        </h4>
        <p>Verifies Podman sockets, PF anchors, <code>cni-epair</code>, FreeBSD UFS <code>vfs</code>, and Linux firewalls, giving copyable shell fixes or one-click setup.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="16 3 21 3 21 8"/><line x1="4" y1="20" x2="21" y2="3"/></svg>
          FreeBSD CNI &amp; Netavark Switch
        </h4>
        <p>Switch FreeBSD Podman hosts between CNI and <code>netavark</code> cleanly while keeping static LAN IPs and DHCP MAC reservations intact.</p>
      </div>
      <div class="showcase-feature-card">
        <h4>
          <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="4 17 10 11 4 5"/><line x1="12" y1="19" x2="20" y2="19"/></svg>
          Editor, Logs &amp; Shell
        </h4>
        <p>Every stack page includes a CodeMirror editor for <code>compose.yaml</code>, <code>Makejail</code>, and <code>.env</code> alongside live ANSI logs and a container shell.</p>
      </div>
    </div>

<div class="fj-section fj-head" id="install">
  <h2>Up and running in a minute</h2>
  <p class="section-desc">Install <code>sysutils/fjord</code> on FreeBSD for native Podman and AppJail orchestration, or install the <code>.rpm</code> / <code>.deb</code> package on Linux for rootful Podman.</p>
</div>

<div class="fj-install-tabs" markdown>

=== "FreeBSD Package"

    ```sh
    pkg install -y fjord

    sysrc podman_service_enable=YES fjordd_enable=YES
    service podman_service start
    service fjordd start
    cat /var/db/fjord/setup-code    # open http://<host>:3567 to sign in
    ```

=== "Linux (.deb / .rpm)"

    ```sh
    V=0.5.0 A=$(uname -m | sed 's/x86_64/amd64/;s/aarch64/arm64/')
    # Fedora / RHEL
    sudo dnf install -y https://github.com/daemonless/fjord/releases/download/v$V/fjord-$V-linux-$A.rpm
    # Debian / Ubuntu
    curl -fsSLO https://github.com/daemonless/fjord/releases/download/v$V/fjord-$V-linux-$A.deb && sudo apt install -y ./fjord-$V-linux-$A.deb

    sudo cat /var/db/fjord/setup-code    # open http://<host>:3567 to sign in
    ```

=== "FreeBSD Binary"

    ```sh
    fetch -o /usr/local/sbin/fjordd https://github.com/daemonless/fjord/releases/latest/download/fjordd-freebsd-$(uname -m)
    fetch -o /usr/local/etc/rc.d/fjordd https://github.com/daemonless/fjord/releases/latest/download/fjordd.rc
    chmod 755 /usr/local/sbin/fjordd /usr/local/etc/rc.d/fjordd
    ln -sf fjordd /usr/local/sbin/fjord

    sysrc fjordd_enable=YES
    service fjordd start    # open http://<host>:3567
    ```

=== "From Source"

    ```sh
    pkg install -y git go npm
    git clone https://github.com/daemonless/fjord && cd fjord
    (cd ui && npm ci && npm run build) && go build -o fjordd ./cmd/fjordd
    install -m 755 fjordd /usr/local/sbin/fjordd
    ln -sf fjordd /usr/local/sbin/fjord
    install -m 755 packaging/fjordd.rc /usr/local/etc/rc.d/fjordd

    sysrc fjordd_enable=YES
    service fjordd start    # open http://<host>:3567
    ```

</div>

<div class="fj-section fj-install" markdown>
  <h2>Plain Compose on Disk, Zero Appliance Lock-In</h2>
  <p class="section-desc">FreeBSD already provides Jails, ZFS datasets, and VNET in the base system without locking you into a captive appliance OS. Catalog manifests add an <code>x-fjord</code> block for the install wizard, then strip it out so <code>/var/db/fjord/stacks/</code> holds standard <code>compose.yaml</code> and <code>.env</code> files.</p>

```yaml title="manifests/jellyfin.yaml"
name: jellyfin
services:
  jellyfin:
    image: ghcr.io/daemonless/jellyfin:pkg # (1)
    restart: unless-stopped
    annotations:
      org.freebsd.jail.allow.mlock: "true" # (2)
    ports:
      - "${WEB_PORT}:8096" # (3)
    volumes:
      - "${CONFIG_DATA}:/config" # (4)
      - "${MOVIES_PATH}:/movies"

x-fjord:
  version: "0.1" # (5)
  info:
    id: jellyfin
    name: Jellyfin
    category: Media Servers
    class: service
    web_port: ${WEB_PORT}
  variables:
    - name: WEB_PORT
      label: Web UI
      type: port
      default: "8096"
    - name: CONFIG_DATA
      label: Configuration directory
      type: zfs_dataset
      default: config
      host_permissions:
        uid: 1000
        gid: 1000
        mode: "755"
    - name: MOVIES_PATH
      label: Movie library
      type: path
      optional: true
  variants:
    - id: pkg # (6)
      label: FreeBSD quarterly packages
      default: true
    - id: pkg-latest
      label: FreeBSD latest packages
```

1.  :material-server: **FreeBSD-Native Image**: Runs directly on the FreeBSD kernel via `ocijail` with zero Linux emulation or VM overhead.
2.  :material-security: **Kernel Jail Parameter**: Standard OCI annotation passed straight to `jail(8)` by `ocijail` for `.NET` memory locking.
3.  :material-lan-connect: **Pre-Flight Port Check**: Probed before anything is written to disk; if `8096` is held, the wizard names the holder and suggests a free port.
4.  :material-database: **Per-App ZFS Dataset &amp; Folder Sets**: On ZFS hosts, `fjord` creates a child dataset (`zroot/containers/jellyfin`), applies `1000:1000` ownership safely via `os.Root`, and pre-fills `MOVIES_PATH` from your Folder Sets.
5.  :material-file-check-outline: **Published JSON Schema (`0.1`)**: Validated against [`fjord-compose-v1.json`](schemas/fjord-compose-v1.json) and stripped when writing `/var/db/fjord/stacks/jellyfin/compose.yaml` to disk.
6.  :material-tag-multiple-outline: **Release Channels**: Choose FreeBSD Quarterly (`pkg`), FreeBSD Latest (`pkg-latest`), or upstream tracks with SBOM package diffs before every update.

</div>

<div class="grid cards fj-cards" markdown>

-   :material-server: **Native FreeBSD Jails**

    ---

    Workloads execute directly on the FreeBSD kernel with native ZFS performance, kernel jail isolation, and VNET or bridge networking.

-   :material-source-branch: **Podman &amp; AppJail Side by Side**

    ---

    Run Podman (`ocijail`) and native FreeBSD jails (`appjail-director`) on the same FreeBSD host, selectable per stack, or run rootful Podman on Linux.

-   :material-console: **Web UI + `fjord` CLI in One Binary**

    ---

    One static Go binary (`fjordd`) serves both the browser UI and the `fjord` CLI (`fjord ls`, `fjord install`, `fjord update --all`, `fjord logs -f`, `fjord rollback`, `fjord exec`).

-   :material-shield-lock-outline: **Real LAN IPs &amp; Local HTTPS**

    ---

    Put services on routable LAN/VLAN addresses (DHCP or static) and pair with the Daemonless Reverse Proxy for instant `https://radarr.apps.lan` names.

-   :material-file-document-edit: **Filesystem as Ground Truth**

    ---

    No internal database or opaque lock files. Stopping or uninstalling `fjordd` leaves your running stacks, `compose.yaml` files, and ZFS datasets untouched.

-   :material-scale-balance: **How fjord Compares**

    ---

    Coming from Portainer, Dockge, Komodo, `bastille`, or `iocage`? Read the [comparison matrix and FreeBSD jail-admin guide](concepts/#7-how-fjord-compares).

</div>

<div class="fj-section">
  <h2>Already running containers? Adopt them.</h2>
  <p class="section-desc">A host built with <code>podman run</code> lines, <code>appjail quick</code>, an Ansible playbook, or a shell script does not have to start over. fjord lists every container and jail no stack owns, shows the stack it would write, and replaces it in place.</p>
</div>

<div class="fj-adopt" markdown>

```
podman run -d --name radarr --network vlan5 --ip 192.168.5.13 --mac-address 0e:05:00:00:00:0d \
  -e PUID=1000 -e PGID=1000 -e TZ=America/New_York \
  -v /containers/radarr:/config -v /nas/media:/media \
  --annotation org.freebsd.jail.allow.mlock=true ghcr.io/daemonless/radarr:latest
```

becomes

```yaml
services:
  radarr:
    image: ghcr.io/daemonless/radarr:latest
    container_name: radarr
    restart: always
    mac_address: 0e:05:00:00:00:0d
    environment:
      - PUID=${PUID}
      - PGID=${PGID}
      - TZ=${TZ}
    volumes:
      - "/containers/radarr:/config"
      - "/nas/media:/media"
    annotations:
      org.freebsd.jail.allow.mlock: "true"
    networks:
      vlan5:
        ipv4_address: 192.168.5.13

networks:
  vlan5:
    external: true
```

On the AppJail engine the same happens for a jail: its image, virtual network and address, exposes, mounts, environment, and jail parameters are read back into an `appjail-director.yml`, `Makejail`, and `template.conf`, the same files a catalog install produces. Each stack keeps its name, IP, and MAC, so DHCP reservations, DNS, and bookmarks keep working.

</div>

<div class="fj-adopt-shot">
  <div class="window-frame">
    <div class="window-header">
      <span class="window-dot red"></span>
      <span class="window-dot yellow"></span>
      <span class="window-dot green"></span>
      <span class="window-title">fjord: adopt</span>
      <span class="window-badge">
        <svg xmlns="http://www.w3.org/2000/svg" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="m21 21-6-6m6 6v-4.8m0 4.8h-4.8"/><path d="M3 16.2V21m0 0h4.8M3 21l6-6"/><path d="M21 7.8V3m0 0h-4.8M21 3l-6 6"/><path d="M3 7.8V3m0 0h4.8M3 3l6 6"/></svg>
        Click to Zoom
      </span>
    </div>
    <a href="img/adopt-dark.png" class="glightbox" data-gallery="fjord-dark">
      <img src="img/adopt-dark.png#only-dark" alt="Containers started by hand, offered for adoption with the stack each becomes" loading="lazy">
    </a>
    <a href="img/adopt-light.png" class="glightbox" data-gallery="fjord-light">
      <img src="img/adopt-light.png#only-light" alt="Containers started by hand, offered for adoption with the stack each becomes" loading="lazy">
    </a>
  </div>
</div>

<div class="fj-section" id="video-walkthrough">
  <h2>6-Minute Walkthrough</h2>
  <p class="section-desc">Watch a fresh FreeBSD 15 package install go from zero to Podman and AppJail stacks, real LAN IP discovery, local HTTPS names, image channel switching, container adoption, and Linux support.</p>
  <div class="window-frame fj-video-frame">
    <div class="window-header">
      <span class="window-dot red"></span>
      <span class="window-dot yellow"></span>
      <span class="window-dot green"></span>
      <span class="window-title">fjord: 6-minute walkthrough</span>
      <a href="https://youtu.be/8S3hEVyCUzc" target="_blank" rel="noopener" class="window-badge">
        <svg xmlns="http://www.w3.org/2000/svg" width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6"/><polyline points="15 3 21 3 21 9"/><line x1="10" y1="14" x2="21" y2="3"/></svg>
        Watch on YouTube
      </a>
    </div>
    <div class="fj-video-embed">
      <iframe
        src="https://www.youtube-nocookie.com/embed/8S3hEVyCUzc?rel=0"
        title="Fjord: Self-Hosted Container &amp; Jail App Store for FreeBSD (Podman, AppJail &amp; Linux)"
        allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
        referrerpolicy="strict-origin-when-cross-origin"
        allowfullscreen
        loading="lazy">
      </iframe>
    </div>
  </div>
</div>

<div class="fj-section">
  <div class="fj-advisory">
    <div class="fj-advisory-icon">
      <svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>
    </div>
    <div class="fj-advisory-content">
      <h4>Sign-In, Built-In Defenses &amp; Network Security</h4>
      <p>fjord requires an administrator sign-in claimed on first boot via a root-only setup code (<code>/var/db/fjord/setup-code</code>), stores bcrypt hashes and SHA-256 session digests, and enforces same-origin CSRF, DNS-rebinding, and WebSocket origin checks. Because <code>fjordd</code> runs as root and listens over plain HTTP on port <code>3567</code> by default, keep port <code>3567</code> on a trusted LAN/VPN or place an HTTPS reverse proxy in front. Read the <a href="security/">Security &amp; Threat Model</a> for deployment setups.</p>
    </div>
  </div>
</div>

<div class="fj-section">
  <h2>Friends in the FreeBSD Ecosystem</h2>
  <p class="section-desc">fjord focuses purely on container and jail stack orchestration. If you want a full-featured hypervisor or a dedicated ZFS storage appliance, explore these FreeBSD ecosystem platforms that support <a href="https://daemonless.io">Daemonless</a> OCI images natively:</p>
</div>

<div class="grid cards fj-cards" markdown>

-   ![Sylve logo](img/logos/sylve.svg){ .fj-logo } **Sylve**

    ---

    **Want a full-featured VM, Jail, and ZFS management platform?** Sylve brings Bhyve virtual machines, FreeBSD Jails, ZFS pools, networking, and clustering together in a single modern web UI with native support for Daemonless OCI containers.

    [:octicons-arrow-right-24: sylve.io](https://sylve.io)

-   ![FreeCORE logo](img/logos/freecore.svg){ .fj-logo } **FreeCORE**

    ---

    **Want a dedicated FreeBSD 15 and OpenZFS storage appliance?** FreeCORE delivers turnkey NAS and ZFS pool management on FreeBSD 15 with native Daemonless container support.

    [:octicons-arrow-right-24: freecore.org](https://freecore.org)

-   ![AppJail logo](img/logos/appjail.png){ .fj-logo } **AppJail**

    ---

    **Want deep CLI jail automation and orchestration?** AppJail is the powerhouse FreeBSD-native jail framework, a first-class engine backend in fjord, and publishes the [AppJail Makejails](https://github.com/AppJail-makejails/central/blob/main/fjord.md) catalog (`https://appjail-makejails.github.io/central/v1/AppJail`).

    [:octicons-arrow-right-24: appjail.readthedocs.io](https://appjail.readthedocs.io)

</div>

<div class="fj-section fj-build" id="build-your-own">
  <div class="fj-build-panel">
    <p class="fj-build-kicker">Open spec &amp; static catalogs</p>
    <h2>Don't like what you see? <span class="fj-build-accent">Build your own.</span></h2>
    <p class="fj-build-desc">The <strong>FJORD spec</strong> (<a href="schemas/fjord-compose-v1.json"><code>fjord-compose-v1.json</code></a> and <a href="schemas/fjord-catalog-v1.json"><code>fjord-catalog-v1.json</code></a>) and static <a href="catalogs/"><strong>catalogs</strong></a> are separate from the <code>fjord</code> app, so any CLI, TUI, or web platform can validate and install from the same manifests.</p>
    <div class="fj-build-slots" aria-hidden="true">
      <span class="fj-build-slot">fjord</span>
      <span class="fj-build-slot">Sylve</span>
      <span class="fj-build-slot">FreeCORE</span>
      <span class="fj-build-slot fj-build-slot--yours">+ yours</span>
    </div>
    <a href="spec/" class="md-button md-button--primary">Read the spec</a>
    <a href="catalogs/" class="md-button">How catalogs work</a>
  </div>
</div>

<div class="fj-section fj-cta">
  <a href="install/" class="md-button md-button--primary">Install fjord</a>
  <a href="demo/" target="_blank" rel="noopener" class="md-button">Try Live Demo</a>
  <a href="concepts/#7-how-fjord-compares" class="md-button">How fjord Compares</a>
  <a href="security/" class="md-button">Security Model</a>
  <a href="roadmap/" class="md-button">Roadmap</a>
  <a href="https://github.com/daemonless/fjord" class="md-button">GitHub Repository</a>
</div>
