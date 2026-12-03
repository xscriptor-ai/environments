---
description: Install, configure and verify a proot-distro container with a pinned image, optional user, shared tmp/X11 and an immediate backup.
agent: termux-proot
---

# Termux proot

Provision a rootless Linux container.

Image and purpose if provided: `$ARGUMENTS`

## Steps

1. Check prerequisites.

   ```sh
   pkg install -y proot-distro
   uname -m
   df -h "$PREFIX"
   proot-distro --version
   ```

2. Search and choose a pinned image.

   ```sh
   proot-distro search <family>
   ```

3. Install with a stable local name.

   ```sh
   proot-distro install <image> --name <name>
   ```

4. Verify login and package manager.

   ```sh
   proot-distro login <name> -- sh -c 'cat /etc/os-release; uname -a'
   ```

5. Create a user if interactive use is expected.

   ```sh
   proot-distro login <name> -- adduser <user>
   proot-distro login <name> --user <user>
   ```

6. Back up immediately.

   ```sh
   proot-distro backup <name> -o ~/backups/<name>-$(date +%F).tar.xz
   ```

7. Report the image, architecture, name and backup path.

## Rules

- Pin tags; avoid `latest`.
- Prefer native architecture; use `--emulator` only when necessary.
- Do not enable systemd.
- Do not claim isolation.
