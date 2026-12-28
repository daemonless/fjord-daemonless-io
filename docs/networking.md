---
title: "Networking & Local HTTPS"
description: "How fjord connects containers and jails on FreeBSD and Linux: bridge, host, dedicated LAN/VLAN addresses (cni-epair, netavark, and macvlan), private stack networks, local HTTPS names, and Self-HTTPS."
---

# Networking &amp; Local HTTPS

Every service in a stack connects to one or more networks, viewable and editable at install time or on the stack's **Services** tab.

---

## 1. Where a Service Can Live

| Network | Reached At | Best For |
| :--- | :--- | :--- |
| **bridge** (default) | Host IP on published ports (`http://host:8181`) | Most single-service apps; zero switch or router setup |
| **host** | Host IP on the ports the process binds directly | mDNS, DHCP, or LAN discovery services (Podman only; not supported on AppJail) |
| **LAN / VLAN** | Dedicated IP on your switch or VLAN (`http://192.168.5.25`) | Giving an app its own LAN IP, router DHCP reservation, firewall rules, and zero port conflicts |
| **private** | Only by sibling services inside the same stack | Databases, caches, and workers (`postgres`, `redis`, `immich-ml`) |

Multi-service stacks attach the web frontend to your default or LAN network and isolate databases and workers on the stack's own private network (`<stack>_default`), never sharing private networks or `epair` interfaces between similarly named stacks.

```mermaid
flowchart TD
    subgraph LAN["LAN / VLAN Network (cni-epair, netavark, or macvlan)"]
        Frontend["Web Frontend: 192.168.5.25"]
        Proxy["daemonless/reverse-proxy: https://app.apps.lan"]
    end
    subgraph Bridge["Host Bridge (PF cni-rdr / netavark)"]
        PubService["Service on Bridge: host:8181"]
    end
    subgraph Private["Private Stack Network (cni-dnsname / aardvark-dns / dnsmasq)"]
        DB["Database / Redis Sidecar"]
    end
    Proxy -->|HTTPS -> Backend| Frontend
    Proxy -->|HTTPS -> Backend| PubService
    Frontend -->|Service DNS| DB
    PubService -->|Service DNS| DB
```

---

## 2. Names &amp; Local HTTPS (`reverse-proxy`) { #names-and-local-https }

When you install the **Daemonless Reverse Proxy** (`daemonless/reverse-proxy`) from the App Store (or link an existing instance under **Settings -> Names**), `fjord` pairs with it automatically over its `/api/v1` names-provider API:

- **One-click HTTPS names**: Give any web stack a clean name such as `https://radarr.apps.lan` in the install wizard (`--given-name radarr` in the [CLI](cli.md)) or later from the **`Open ▾`** menu (**By name**, **Direct**, **Change name**, **Remove name**, or **Never name this**).
- **Daemon-owned registration**: `fjordd` registers the name as soon as the stack's stay-up check passes, syncs the app icon to the proxy dashboard, fills `name_env` / `behind_proxy` variables when declared, and records the assigned URL in **Output**.
- **Automatic target tracking**: If a stack's port or LAN IP changes later, `fjordd` re-probes and updates its upstream target on `reverse-proxy` automatically, and removes the host entry on stack teardown.
- **Multi-host linking**: Multiple `fjord` hosts on your network (FreeBSD and Linux) can share one `reverse-proxy` appliance by pasting a one-time pairing link in **Settings -> Names**.

### Setting up local DNS &amp; trusting the CA

1. **Point DNS at the proxy**: In your router or local DNS resolver (OPNsense Unbound, AdGuard Home, Pi-hole, or `dnsmasq`), add a wildcard host override pointing `*.apps.lan` (or your chosen domain) to your `reverse-proxy` IP address.
2. **Trust the local root CA** (private domains only): Click the shield chip beside **Open** (or the trust link in **Settings -> Names**) to download and install the proxy's root certificate on your laptops and phones. Public domains using ACME certificates skip this step.

### Self-HTTPS (publishing `fjord` itself over HTTPS)

Once a names provider is paired, open **Settings -> Names** to publish `fjord` itself at an HTTPS address (for example `https://fjord.apps.lan`):

- `fjordd` registers its own host entry on the proxy, updates `FJORD_ALLOWED_HOSTS` and trusted proxy headers automatically, and tracks the proxy's IP if it changes.
- **60-second safety revert**: After turning on **Require HTTPS**, you have 60 seconds to confirm you can reach `fjord` at the new HTTPS address. If you do not confirm in time, `fjordd` reverts plain HTTP access automatically.
- **Emergency recovery**: If a proxy outage ever locks you out of `fjord`, run `fjord allow-http` on the host as root to re-enable plain HTTP immediately.

---

## 3. Dedicated LAN &amp; VLAN Networks

![The Networks page: built-in networks, LAN networks on host bridges, and private stack networks](img/networks-dark.png#only-dark)
![The Networks page: built-in networks, LAN networks on host bridges, and private networks](img/networks-light.png#only-light)

A LAN network attaches containers or jails directly to a physical interface or VLAN so each workload gets its own L2 address on your network.

=== "FreeBSD (`bridge(4)`, `cni-epair` &amp; `netavark`)"

    Create a host bridge in `/etc/rc.conf` before adding a LAN network in `fjord`:

    ```sh title="/etc/rc.conf (single LAN)"
    cloned_interfaces="bridge0"
    ifconfig_re0="up"
    ifconfig_bridge0="inet 192.168.1.10/24 addm re0 up"
    defaultrouter="192.168.1.1"
    ```

    ```sh title="/etc/rc.conf (unnumbered VLAN bridge)"
    vlans_igb0="20"
    cloned_interfaces="bridge20"
    ifconfig_igb0_20="up"
    ifconfig_bridge20="addm igb0.20 up"
    ```

    - **CNI (`cni-epair` v1.2.1+)**: Installed in one click from **Setup** or **System -> Checks**. Version `1.2.1+` isolates container DHCP client IDs so containers never overwrite your host's DHCP hostname on your router.
    - **Netavark on FreeBSD**: On hosts with FreeBSD `netavark` support, `fjord` follows the active network backend automatically, checks the three PF anchors `netavark` requires, and switches cleanly between CNI and `netavark` from **System -> Checks** (`netavark-migrate`).
    - **Wire Probe**: When creating a LAN network on an unnumbered VLAN bridge, `fjordd` runs a caged DHCP probe to auto-fill and validate the subnet and gateway.

=== "Linux (`macvlan` &amp; `netavark`)"

    - **Driver**: Creates a Podman `macvlan` network bound to your host NIC or VLAN sub-interface (`eth0`, `eno1.20`).
    - **VLAN sub-interface example**:

    ```sh
    sudo nmcli con add type vlan ifname eno1.20 dev eno1 id 20 ipv4.method disabled ipv6.method ignore
    ```

    - **DHCP or Pool**: For DHCP leases on Linux, enable Netavark's DHCP proxy (`sudo systemctl enable --now netavark-dhcp-proxy.socket`); `fjord` pins the container MAC so router reservations stay permanent. Alternatively, use a **Pool** range where `fjord` pins static IPs directly.

### Address Allocation Modes
- **DHCP**: Your router assigns the lease; `fjord` pins and saves the container's MAC address in `compose.yaml` so leases and router reservations persist across updates and reboots. Stacks whose network returns no DHCP lease during host boot are retried automatically.
- **Pool**: `fjord` allocates an unused IP from a range you define, probing the wire via BPF ARP (on FreeBSD) and ICMP first so an address already held by another device on your LAN is skipped automatically.
- **Static**: You assign each service's IPv4 (and optional IPv6) address explicitly. Reusing an IP held by a *stopped* stack shows a warning rather than a hard block so you can intentionally replace retired stacks.

### Editing Existing Networks &amp; Attached Apps
- **Attached apps list**: Each network row shows a clickable count pill (`N apps`) that expands an inline list of attached stacks (running status dot, clickable stack link, live or pinned IPs, and `pinned`/`stopped` badges) alongside any unmanaged external containers.
- **Safe in-place editing**: Clicking **Edit** on a network opens an editor that protects attached apps:
    - **Idle networks** (0 attached apps) can be edited in full across both FreeBSD CNI conflists and Linux/FreeBSD `netavark` networks.
    - **Attached CNI conflists** lock breaking fields (bridge, address mode, IPv4 subnet) while allowing safe updates to gateway, pool range, IPv6 segment, MTU, and optional DHCP segment. Any edit that would invalidate a stack's pinned IPv4 or IPv6 address (or collide with its gateway) is refused before saving.
    - **Attached `netavark` networks** are locked until their attached apps are moved or stopped, because `netavark` fixes network parameters at creation time.

---

## 4. Private Stack Networks &amp; Service Discovery

Multi-service stacks declare `x-fjord.networking` and `x-fjord.hostnames` in their manifest so the web frontend sits on your chosen network (`default`) while databases, caches, and workers stay on an isolated `private` network:

- **Podman service DNS**: Services sharing a stack network resolve each other by compose service name (`postgres://database:5432`) via `cni-dnsname` on FreeBSD (`aardvark-dns` on Linux), checked automatically under **System -> Checks**.
- **Isolated naming**: Because every stack gets its own private network (`<stack>_default`), two stacks that both define a `postgres` or `redis` service never collide.
- **AppJail virtual &amp; LAN networks**: AppJail stacks and persistent jails run on virtual NAT bridges (`appjail-nat` PF anchors) with automatic `dnsmasq` service discovery across dynamic bridges from first boot, or directly on LAN bridges with fixed or DHCP-acquired addresses.

---

## 5. Common Networking Pitfalls

| Symptom | Cause | Fix |
| :--- | :--- | :--- |
| **Containers cannot resolve DNS on FreeBSD `netavark`** | Both a `bridge(4)` interface and its member NIC (`re0`) hold an IP or DHCP lease, splitting the default route from the LAN subnet so `nat on <default_if>` misses LAN DNS. | Put the host IP on `bridge0` only and set `ifconfig_re0="up"` (no `DHCP` or IP on the member NIC). |
| **Published bridge port works from LAN, times out from host itself** | FreeBSD PF `rdr` does not hairpin traffic originating on the host itself unless `pf-local` is configured. | Run the `pf-local` check under **System -> Checks** or test from another LAN host. |
| **Linux `macvlan` DHCP containers fail to get a lease** | `netavark-dhcp-proxy.socket` is not enabled on the host. | Run `sudo systemctl enable --now netavark-dhcp-proxy.socket`, or switch the network to **Pool** mode. |
| **Linux `macvlan` container cannot reach its own host IP** | Linux `macvlan` blocks container-to-host communication on the same NIC by kernel design. | Put `reverse-proxy` on the same `macvlan` network as the containers it proxies, or run a host macvlan shim interface. |
| **AppJail install refuses `host` network** | AppJail jails use VNET virtual or LAN bridges rather than Podman's `network_mode: host`. | Pick `bridge` (virtual NAT) or a LAN bridge for AppJail stacks. |
