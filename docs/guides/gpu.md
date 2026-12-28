# GPU acceleration

When an app declares `x-fjord.hardware.gpu` and your host exposes a matching DRM render node (`/dev/dri/renderD*`), fjord turns **Use host GPU** on by default during install. You can toggle it off per app at install time or later from the stack page.

fjord does **not** install kernel drivers or edit `/etc/devfs.rules`. Device rules are scoped to each container or jail and removed cleanly when you turn GPU off.

## FreeBSD setup

For detailed driver and firmware compatibility by GPU generation, see the [FreeBSD Graphics Wiki](https://wiki.freebsd.org/Graphics) and the [FreeBSD Handbook](https://docs.freebsd.org/en/books/handbook/x11/#x-graphic-card-drivers).

1. Check which GPU is installed:

   ```sh
   pciconf -lv | grep -B1 -A3 class=0x03
   ```

2. Install the DRM kernel module and GPU firmware metaport:

   ```sh
   pkg install drm-kmod
   ```

   On FreeBSD 15, `FreeBSD-ports-kmods` is enabled by default in `/etc/pkg/FreeBSD.conf` so `drm-kmod` pulls the release-matched DRM driver and `gpu-firmware-kmod` automatically. If you need to pin a specific branch (for example `drm-66-kmod` on older hardware), install it directly from `FreeBSD-ports-kmods`.

3. Load the driver for your GPU and persist it across reboots:

   - **Intel:**

     ```sh
     kldload i915kms
     sysrc kld_list+=i915kms
     ```

   - **AMD:**

     ```sh
     kldload amdgpu
     sysrc kld_list+=amdgpu
     ```

4. Verify the render node exists:

   ```sh
   ls -la /dev/dri /dev/drm
   ```

   You should see `/dev/dri/renderD128` pointing to `../drm/128`.

5. Refresh **System -> Checks** in fjord. The `gpu-dri` check will report your detected GPU vendor.

## Linux setup

Ensure the host kernel driver is loaded and a render node exists:

```sh
ls -la /dev/dri/renderD*
```

On Debian/Ubuntu/Fedora hosts with Intel or AMD GPUs this is normally available out of the box. Refresh **System -> Checks** in fjord after any driver change.

## Troubleshooting

- **"No GPU detected on this host; running on CPU."** Either no GPU is present, the GPU is passed through to a VM, or the host DRM driver is not loaded yet.
- **"Requires intel GPU (found AMD GPU); running on CPU."** The app only supports the listed vendor(s) (for example OpenVINO on Intel iGPUs). Optional apps still install and run on CPU.
- **Permissions inside FreeBSD Podman containers:** On `ocijail` 0.6.1, passed-through `/dev/drm/<N>` nodes can appear as `0600 root:video` inside the container. Images that support GPU acceleration adjust group membership (`VIDEO_GID`) and `0660` permissions at container start.
