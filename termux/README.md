# Termux Pack — agents, skills, commands and docs (December 2026)

Agent, skill, command and documentation pack for OpenCode covering **Termux** on Android and **proot-distro** rootless Linux containers.

Baseline verified against primary sources on **2026-12-03**:

- Termux app **v0.118.3** stable, **v0.119.0-beta.3** beta (F-Droid or GitHub builds; Google Play builds are deprecated).
- Termux packages: rolling `main`, `x11`, `root` and `tur` repositories.
- proot-distro **v5.11.0** (2026-12-01), the Python/OCI rewrite.
- Termux:X11 nightly app plus the `termux-x11-nightly` package.
- Termux:API **v0.53.0**, Termux:Widget **v0.15.0**, Termux:Tasker **v0.9.0**.
- termux-services (runit) and termux-tools from the rolling `main` repository.

## Scope

This pack is about running a usable Linux userland on an Android device **without root**:

- Termux application, plugins, package management, storage, services and Android APIs.
- proot-distro v5 containers pulled from Docker/OCI registries or built from Dockerfiles.
- Graphical desktops through Termux:X11, with audio and optional GPU acceleration.
- Development toolchains, servers, SSH and remote access, automation, hardening and troubleshooting.

It is not about rooting, custom ROMs, kernel development or Android app development.

## Contents

- `agents/` — 10 subagents with OpenCode frontmatter:
  - `termux-environment` — app sources, prefix and home layout, plugins, termux-tools, shebangs.
  - `termux-packages` — repositories, mirrors, TUR, `.deb` packaging, on-device builds.
  - `termux-proot` — proot-distro v5 lifecycle, OCI images, backup and migration.
  - `termux-desktop` — Termux:X11 desktops, audio, GPU, launch scripts.
  - `termux-api` — Android hardware and UI APIs from scripts.
  - `termux-networking` — sshd, ports, tunnels, local servers, SSH exposure.
  - `termux-development` — language toolchains, native extensions, NDK cross-compilation.
  - `termux-automation` — Termux:Boot, cron, runit, widgets, Tasker intents.
  - `termux-troubleshooting` — signal 9, repositories, proot, X11 and recovery.
  - `termux-security` — permissions, source trust, SSH, images, secrets, backups.
- `skills/` — 14 deep-reference skills with `references/`:
  - `termux` — platform model, paths, plugins, differences from Linux.
  - `termux-packages` — `pkg`/`apt`, repositories, mirrors, TUR, building packages.
  - `termux-storage` — shared storage, SAF, scoped storage, file exchange.
  - `termux-services` — runit supervision without systemd.
  - `termux-api` — command catalog, permissions, automation patterns.
  - `termux-x11` — X server, flags, proot wiring, scaling, lifecycle.
  - `termux-desktop` — desktop stacks, audio, GPU acceleration, launch flow.
  - `proot-distro` — v5 CLI, images, login, storage, environment, limitations.
  - `proot-distro-images` — Dockerfile builds, servers, cross-arch, backup.
  - `termux-networking` — sshd, tunnels, reverse SSH, adb, exposure.
  - `termux-development` — compilers, runtimes, editors, databases, build constraints.
  - `termux-automation` — boot, cron, services, intents, widgets, Tasker.
  - `termux-troubleshooting` — evidence-driven diagnosis and recovery.
  - `termux-security` — threat model and hardening checklist.
- `commands/` — 5 commands:
  - `/termux-setup` — bootstrap a new Termux installation.
  - `/termux-proot` — install or enter a proot-distro container.
  - `/termux-desktop` — install and launch a Termux:X11 desktop.
  - `/termux-diag` — collect diagnostics and map a failure to a fix.
  - `/termux-backup` — back up prefix, home and containers.
- `docs/` — state of the ecosystem, source map and end-to-end recipes.

## Key findings this pack corrects

1. **proot-distro v5 is a different tool from v4.** It was rewritten in Python and no longer ships distribution plugins. `proot-distro install ubuntu` is now an **OCI image reference**, not a distro alias. Install with tags such as `ubuntu:24.04`, `debian:12`, `alpine:3.21`, `fedora:44`, `archlinux/archlinux`, or `termux/termux-docker`. New commands include `search`, `run`, `build`, `push`, `ps`, `kill`, `copy` and `sync`. The project claims roughly 80 percent compatibility with v4 and auto-migrates legacy `installed-rootfs/` containers on first login.
2. **The Termux app stable line is still 0.118.3.** For Android 12+ the dominant reliability problem is the Android **phantom process killer**, not Termux itself. Symptom: `[Process completed (signal 9) - press Enter]`. Mitigation is an Android developer-options toggle on Android 14+, or an `adb`/`root` setting on 12L/13, plus battery-optimization exemptions.
3. **Termux is not a Linux distribution.** It runs as an Android app UID with no root, no FHS `/usr`, no systemd, no setuid and no kernel modules. The prefix is `/data/data/com.termux/files/usr`; `$TMPDIR` is wiped when the app restarts. Shebangs must point at the Termux prefix, and `termux-exec` only helps inside Termux-managed shells.
4. **There is no init system.** `termux-services` provides runit supervision (`$PREFIX/var/service`, `sv`, `sv-enable`, `sv-disable`, logs under `$PREFIX/var/log/sv/`). Inside proot there is no systemd either; start long-running processes directly or supervise them from Termux.
5. **Termux:X11 needs both an app and a package.** Install the Termux:X11 APK from its nightly release and `termux-x11-nightly` from `x11-repo`. For containers, bind the Termux temp directory (`proot-distro login --shared-tmp --shared-x11`) and export `DISPLAY`.
6. **GPU acceleration is optional and device-specific.** VirGL (`virglrenderer-android`) is the compatibility path. Zink over Vulkan is faster on supported Qualcomm/Adreno devices. CPUs fall back to `llvmpipe`. Verify with `glxinfo -B` rather than assuming.
7. **Termux:API is two components.** The `termux-api` package only provides client scripts; the Termux:API app implements the Android calls. They must be installed from the same signing source. Permissions are Android runtime permissions, and some APIs are restricted or unavailable on newer Android versions.
8. **Repository facts:** `science` and `games` repositories were merged into `main` and their repo packages should be removed. The supported optional repositories are `x11-repo`, `root-repo` and the community `tur-repo`. Use `termux-change-repo` when the default mirror is unreachable.
9. **Storage is Android storage.** `termux-setup-storage` exposes `~/storage/*` symlinks into shared storage. External storage is not a good place for executables, symlinks or a proot rootfs. Use SAF or the app-private prefix for real work.
10. **proot is not a security boundary.** Root inside a container is fake UID mapping to the Termux app UID. It gives no namespaces, no cgroups, no real mounts, no `systemd`, no nested proot and no kernel isolation. Untrusted images can read every path you bind into them.

## Install the pack

```bash
# Agents (flat copy, as OpenCode expects)
cp agents/*.md ~/.config/opencode/agents/
# Skills (one folder per skill)
cp -r skills/* ~/.config/opencode/skills/
# Commands
cp commands/*.md ~/.config/opencode/commands/
```

Restart OpenCode afterwards. The agents ship with `edit: allow` and `bash: ask`; adjust the permission block if you prefer a different approval policy.

## Recommended flow

1. `termux-environment` validates the install source, updates packages, enables storage and chooses a wake-lock policy.
2. `termux-packages` adds `x11-repo`, `tur-repo` or `root-repo` only when needed and explains the mirror.
3. `termux-proot` installs an OCI image by tag and creates the container layout.
4. `termux-desktop` wires Termux:X11, audio and the launch script when a GUI is required.
5. `termux-networking` exposes SSH or a tunnel only after keys and permissions are correct.
6. `termux-automation` moves repeatable work into boot scripts, services or widgets.
7. `termux-troubleshooting` and `termux-security` are the cross-cutting review passes.

## Primary sources

`termux/termux-app`, `termux/proot-distro`, `termux/termux-packages`, `termux/termux-x11`, `termux/termux-api`, `termux/termux-services`, `termux/termux-tools`, `termux-user-repository/tur`, the Termux package mirrors and the Termux wiki. Full links and verification dates are in [`docs/sources.md`](docs/sources.md).
