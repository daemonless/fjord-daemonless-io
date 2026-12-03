---
title: "Security & Threat Model"
description: "fjord's host privilege model, built-in sign-in, session hashing, CSRF/DNS-rebinding/WebSocket origin defenses, filesystem confinement, and HTTPS deployment patterns."
---

# Security &amp; Threat Model

`fjord` manages host container and jail runtimes directly on FreeBSD and Linux. This page documents its privilege boundary, the built-in application defenses enforced by `fjordd`, and recommended network setups for LAN and remote access.

---

## 1. Host Privilege Boundary (`uid 0`)

`fjordd` runs as **`root` (`uid 0`)**. On FreeBSD and Linux, creating VNET jails, provisioning and rolling back per-app ZFS child datasets, loading Packet Filter (`pf`) redirection anchors, running caged DHCP wire probes, and driving rootful `podman.sock` and `appjail` require root privileges.

Because a signed-in administrator can edit `compose.yaml` (mounting host paths or joining host networks) and open interactive container or jail shells, **an authenticated `fjord` session is equivalent to root on that host**. `fjord` is built for single-administrator homelabs, appliances, and private servers, not untrusted multi-tenant shared hosting.

---

## 2. Built-In Application Defenses

Even on a private LAN, `fjordd` assumes the operator's browser visits untrusted websites and that unauthenticated LAN hosts may probe port `3567`:

- **Root-claimed first boot (`setup-code` &amp; `fjordd passwd`)**: On a fresh install with no account, `fjordd` writes a random one-time claim code to `/var/db/fjord/setup-code` (`0600`, readable only by `root`). No LAN peer or scanner can claim the instance without reading that file as `root` on the host, or pre-creating credentials headless via `fjordd passwd --password-stdin`.
- **Hashed credentials &amp; non-replayable session storage (`auth.json`)**: Passwords are stored as **bcrypt (cost 12)** hashes in `/var/db/fjord/auth.json` (`0600`, written atomically under `flock` + `fsync`). Browser sessions use 32-byte random tokens where only the **SHA-256 digest** is persisted on disk, so backups of `/var/db/fjord` never hold live session cookies. Running `fjordd passwd` resets credentials and revokes every session immediately.
- **Brute-force &amp; CPU exhaustion limits**: After 5 failed sign-in or setup-code attempts from a client address (grouping IPv6 clients by `/64` prefix), wait times double per miss up to 5 minutes, and global concurrent password verifications are capped at 8 to prevent bcrypt CPU exhaustion. Recent failed sign-ins and logins from unseen addresses appear in **Settings → Account**.
- **CSRF, DNS-rebinding &amp; WebSocket origin guards**:
  - Session cookies (`fjord_session`) set `HttpOnly`, `SameSite=Strict`, `Path=/`, and `Secure` (over TLS or a trusted HTTPS proxy).
  - Mutating HTTP requests and interactive WebSocket shell upgrades enforce same-origin headers (`Sec-Fetch-Site`, `Origin` explicitly rejecting `"null"` opaque origins, and `Referer`), with an 8 MiB request body cap.
  - Requests carrying unrecognized `Host` headers are rejected unless listed in `FJORD_ALLOWED_HOSTS`, blocking browser DNS-rebinding attacks against LAN instances.
- **Stack-bounded `exec` &amp; capability gates**: WebSocket shell (`exec`) connections verify that the requested container or jail belongs to the target stack. Catalog installs hold privileged flags (`privileged`, `cap_add`, `devices`, `pid: host`, `allow.mlock`, and custom host bind mounts) behind an explicit approval checkbox.
- **Filesystem, ZFS &amp; log hygiene**:
  - `fjordd` compiles with `CGO_ENABLED=0` as a single static Go binary.
  - Host directory ownership setup uses Go's directory-scoped `os.Root` (`O_RESOLVE_BENEATH` / `openat2`) and `os.Lchown` so symlinks planted inside container data folders cannot escape onto the host filesystem.
  - ZFS dataset names and snapshot notes strip control characters and reject leading `-` flags.
  - Failed deployment and update excerpts in **History** automatically redact inline URL credentials, `Authorization` headers, and declared secret variables.
  - Local [`fjord` CLI](cli.md) commands talk over a `0600` root-only Unix domain socket (`/var/db/fjord/fjordd.sock`) without exposing loopback HTTP tokens.

---

## 3. Transport Encryption &amp; Deployment Patterns

By design, `fjordd` keeps TLS and ACME certificate machinery out of the daemon binary and speaks plain HTTP on `:3567` by default. Over plain HTTP, passwords and session cookies cross the wire unencrypted.

!!! warning "Never Expose Port `3567` to the Public Internet"
    Keep `:3567` restricted to loopback, a trusted management VLAN, or an encrypted proxy/VPN using one of the three reference setups below.

### Pattern A: HTTPS Reverse Proxy (Recommended on LANs)

Place the [Daemonless Reverse Proxy](networking.md#names-and-local-https), Caddy, or Traefik in front of `fjordd`, bind `fjordd` to loopback (or your container-bridge IP), trust the proxy's forwarded headers, and list its hostname:

=== "FreeBSD (`/etc/rc.conf`)"

    ```sh
    # Proxy running on the same host (host networking)
    sysrc fjordd_env="FJORD_LISTEN=127.0.0.1:3567 FJORD_TRUSTED_PROXY=127.0.0.1 FJORD_ALLOWED_HOSTS=fjord.apps.lan"
    service fjordd restart
    ```

=== "Linux (`systemd` drop-in / `/etc/default/fjordd`)"

    ```sh
    # /etc/default/fjordd
    FJORD_LISTEN=127.0.0.1:3567
    FJORD_TRUSTED_PROXY=127.0.0.1
    FJORD_ALLOWED_HOSTS=fjord.apps.lan
    ```

*(If the reverse proxy runs inside a bridge or VNET container/jail rather than host networking, bind `FJORD_LISTEN=<host-bridge-ip>:3567` or restrict external access to `:3567` in `pf` / `firewalld` / `ufw`, and set `FJORD_TRUSTED_PROXY=<proxy-ip-or-cidr>` so `fjordd` marks session cookies `Secure` and records real client addresses.)*

### Pattern B: Loopback + SSH Tunnel or Private Mesh (`Tailscale` / `WireGuard`)

Bind `fjordd` strictly to loopback (`FJORD_LISTEN=127.0.0.1:3567`) or your Tailscale/WireGuard interface IP and connect over an encrypted tunnel:

```sh
ssh -L 3567:127.0.0.1:3567 root@host
# Open http://localhost:3567 in your local browser
```

### Pattern C: External SSO Proxy (`Authelia`, `Authentik`, `Pocket ID`)

When an authenticating reverse proxy enforces MFA or SSO in front of `fjord`, set `FJORD_AUTH=none`. As a safety check, **`fjordd` refuses to start with `FJORD_AUTH=none`** unless either:

1. `FJORD_LISTEN` is bound strictly to loopback (`127.0.0.1` or `::1`), or
2. `FJORD_TRUSTED_PROXY` explicitly names the proxy's IP address or CIDR, causing `fjordd` to reject (`403`) all direct requests from any other address.

---

## 4. Reporting Vulnerabilities

Please **do not** open a public GitHub issue for security vulnerabilities. Email reports directly to **`daemonless@daemonless.io`** with the affected version, OS, engine, and reproduction steps; see [`SECURITY.md`](https://github.com/daemonless/fjord/blob/main/SECURITY.md) in the repository for details.
