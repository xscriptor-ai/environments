---
description: Bootstrap a fresh Termux installation: update packages, grant storage, install core tools, verify paths and configure wake locks.
agent: termux-environment
---

# Termux Setup

Bootstrap Termux for first use, or repair a partially configured install.

Target or context if provided: `$ARGUMENTS`

## Steps

1. Inspect current state.

   ```sh
   termux-info
   whoami
   echo "$PREFIX $HOME $TMPDIR"
   df -h "$HOME"
   ```

2. Update and upgrade.

   ```sh
   pkg update -y && pkg upgrade -y
   ```

3. Grant storage access and core tooling.

   ```sh
   termux-setup-storage
   pkg install -y git curl wget nano jq openssh termux-api
   ```

4. Verify shebang handling and paths.

   ```sh
   command -v bash
   head -n1 "$(command -v termux-setup-storage)"
   termux-info
   ```

5. Configure wake lock only if the user needs background work.

   ```sh
   termux-wake-lock
   ```

6. Report what changed and what the user must set in Android:
   - Battery optimisation unrestricted.
   - Storage permission granted.
   - Android 12-13 phantom process fix; Android 14 child-process toggle.

## Rules

- Do not run `pkg` as root.
- Do not install `root-repo` without a rooted device.
- Keep output concise and list manual Android steps separately.
