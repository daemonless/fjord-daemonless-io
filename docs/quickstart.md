---
title: "First Steps"
description: "A practical 10-minute walkthrough from first sign-in to Setup, storage Folder Sets, your first installed app, local HTTPS names, and ZFS restore points."
---

# First Steps

Once `fjordd` is installed and running (see [Installation](install.md)), this walkthrough takes you from a fresh host to your first running app, clean local HTTPS names, and a verified restore point.

---

## 1. Claim Your Administrator Sign-In

On first start, `fjordd` writes a one-time setup code readable only by `root`:

```sh
cat /var/db/fjord/setup-code
```

Open `http://<host>:3567` in your browser, paste the setup code, and choose your administrator username and password. `fjordd` removes the setup code as soon as the account is created.

---

## 2. Complete the Setup Checks

After signing in, `fjord` opens **Setup** to verify that your host is ready before you install any containers:

1. **Confirm App Data storage**: Pick the root directory where apps keep their own configuration and databases (for example `/containers` or `/var/db/fjord/containers`).
   - On **ZFS hosts**, choose a ZFS dataset mountpoint so every new app gets its own child dataset (`zroot/containers/<app>`) with automatic pre-update and daily restore points.
   - On **FreeBSD UFS hosts**, Setup appears with Storage first and offers a one-click switch from Podman's default `zfs` storage driver to `vfs`.
2. **Review host checks**: Setup verifies the Podman API socket, `podman-compose`, Packet Filter (`pf`) anchors on FreeBSD (or firewalld/nftables on Linux), `fdescfs`, and AppJail if installed.
   - Any missing host configuration shows either a one-click **Set up** button or the exact shell command to run yourself.
3. **Optional Folder Sets**: Under **Settings -> Storage**, define shared folders you reuse across apps (such as `Movies`, `TV`, `Downloads`, or `Photos`). When you install an app that accepts those folders, the wizard pre-fills them for you in one click.

---

## 3. Install Your First App

1. Open **Store** in the sidebar and search for an app (for example **Radarr**, **Jellyfin**, or **OpenSpeedTest**).
2. Click **Install** to open the three-level install wizard:
   - **Top level (required)**: App name, optional HTTPS name (if paired with a reverse proxy), and any required inputs with no default.
   - **Options**: Release channel (`latest`, `pkg`, `pkg-latest`), App Data location, shared library folders, ports, networking, and GPU passthrough (when supported).
   - **Advanced**: Rarely changed environment variables (`PUID`, `PGID`, `TZ`) and container runtime details.
3. Click **Install** and watch the live **Output** stream. `fjordd` runs pre-flight checks (ports, paths, architecture), generates any required secrets automatically, pulls the image, starts the stack, and watches it stay healthy for 60 seconds.
4. Click **Open** in the stack header to launch the app. If the app ships with initial or generated login credentials, click **Sign in** right beside **Open** to copy them.

Prefer the terminal? Run `fjord install <app>` for an interactive terminal configurator, or preview everything non-interactively with `fjord install <app> --plan`.

---

## 4. Give Apps Clean Local HTTPS Names (Optional)

Instead of remembering `http://192.168.1.10:7878` and `:8096`, you can pair `fjord` with the **Reverse Proxy** app from the Store:

1. Install **Reverse Proxy** from the Store (put it on a LAN address or ports `80`/`443`) and finish its first-run setup link to pick your domain (for example `apps.lan` or `home.example.com`).
2. Point your router or local DNS wildcard (`*.apps.lan`) at the Reverse Proxy's IP and trust its local root CA on your devices if using a private domain.
3. Every future install wizard now offers an **Open it at `https://<app>.apps.lan`** toggle, and existing stacks can be given a name from their **Settings** tab.
4. You can also publish `fjord` itself over HTTPS under **Settings -> Names** (with a 60-second automatic safety revert if you cannot reach the new address).

See [Networking &amp; Local HTTPS](networking.md) for bridge, VLAN, `netavark`, and DNS recipes.

---

## 5. Create a Persistent Jail or Container (Optional)

Need a long-lived shell environment (for compiling, `pkg` / `apt` services, or lab hosts) instead of a catalog app?

1. Click **Create your own** in the sidebar and choose **Jail** (on FreeBSD) or **Container**.
2. Pick a curated base image from **FreeBSD Bases** (`base-rcd`, `base-exec`, official FreeBSD `base.txz`) or **Linux Bases** (`debian`, `ubuntu`, `alpine`, `fedora`).
3. Use the stack's **Packages** tab to install OS packages, the **Services** tab to manage `rc.d` daemons, and the bottom **Shell** drawer for a persistent terminal session that stays alive across browser reloads.

---

## 6. Save a Restore Point and Keep Apps Updated

- **Restore points**: On ZFS-backed stacks, open the stack's **History** tab (or run `fjord snapshot <stack> save --note "before tweak"`) to take an instant snapshot before risky config changes. You can roll back either the container image or both the image and its ZFS data in one click.
- **Updates**: When an image update arrives, `fjord` shows the version jump and exact **SBOM package diff** before you click **Update**. Enable **Keep up to date** per stack (or set a nightly window in **Settings -> Maintenance**) for unattended patch/minor updates with automatic ZFS snapshot rollback if a container fails its 30-second health watch.

---

## Next Guides

- [Architecture &amp; Core Concepts](concepts.md): Understand how the FJORD spec, catalogs, and `fjord` app fit together.
- [Operating Guide](using.md): Full reference for stacks, persistent jails, storage, cleanup, and settings.
- [Networking &amp; Local HTTPS](networking.md): Bridges, VLANs, `cni-epair` vs `netavark`, private stack networks, and local HTTPS.
- [Catalogs &amp; Publishing](catalogs.md): Built-in feeds, community catalogs, and publishing your own 2-file catalog.
