---
description: Back up and verify Termux prefix, home and proot containers, with encryption guidance for off-device storage.
agent: termux-security
---

# Termux Backup

Create a complete, restorable backup set.

Destination or scope if provided: `$ARGUMENTS`

## Steps

1. Check free space and create a destination.

   ```sh
   df -h "$HOME"
   dest="${1:-$HOME/backups/$(date +%F)}"
   mkdir -p "$dest"
   ```

2. Back up the prefix, home and containers.

   ```sh
   termux-backup "$dest/prefix.tar.xz"
   tar -C "$HOME" -cJf "$dest/home.tar.xz" --exclude=backups .
   proot-distro list
   proot-distro backup <name> -o "$dest/<name>.tar.xz"
   ```

3. Encrypt if the backup leaves the device.

   ```sh
   age -p -o "$dest/home.tar.xz.age" "$dest/home.tar.xz"
   ```

4. Verify archives open.

   ```sh
   tar -tf "$dest/home.tar.xz" | head
   tar -tf "$dest/prefix.tar.xz" | head
   ```

5. Document the restore order: prefix, home, then containers.

   ```sh
   termux-restore "$dest/prefix.tar.xz"
   tar -C "$HOME" -xJf "$dest/home.tar.xz"
   proot-distro restore <name> -i "$dest/<name>.tar.xz"
   ```

## Rules

- `termux-restore` is destructive; warn the user.
- Never store unencrypted secrets off-device.
- Test that archives list before considering the backup done.
- Keep at least one copy outside the phone.
