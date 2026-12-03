# Termux and proot-distro: state of the ecosystem (December 2026)

This dossier describes the Termux platform as it exists at the end of 2026, with
emphasis on what is safe to rely on and what has changed recently. It is meant
to be read before the technical skills; the skills contain the commands.

Verification date: **2026-12-03**.

## 1. Version baseline

| Component | Version / channel | Notes |
|---|---|---|
| Termux app | `v0.118.3` stable, `v0.119.0-beta.3` beta | Android 7+; stable and beta lines are separate; GitHub and F-Droid builds use different signing keys. |
| Termux packages | rolling | `main`, `x11`, `root` repositories; community `tur` repository. |
| proot-distro | `v5.11.0` (2026-12-01) | Python rewrite; OCI/Docker images; v5.0.2 was the first v5 release in May 2026. |
| Termux:X11 | nightly app + `termux-x11-nightly` package | No stable semver line; use the nightly release tag consistently. |
| Termux:API | `v0.53.0` | App plus `termux-api` package. |
| Termux:Widget | `v0.15.0` | Launcher shortcuts and widgets. |
| Termux:Tasker | `v0.9.0` | Plugin host integration and `RUN_COMMAND` intent. |
| termux-services | rolling | runit-based supervision. |
| termux-tools | rolling | `pkg`, `termux-change-repo`, `termux-info`, `termux-backup`, `termux-setup-storage`, wake locks and more. |

The stable Termux app has not moved since May 2025. The beta line carries 0.119
changes such as the project-directory layout. Treat the stable line as the
default and the beta as an opt-in test target.

## 2. What Termux is and is not

Termux is an Android terminal application. It ships a bootstrap of packages and
a prefix at `/data/data/com.termux/files/usr`. It runs under the Android app
sandbox as a normal application UID. Consequences:

- No root, no setuid, no arbitrary `/etc`, `/usr` or `/bin`.
- No systemd, no OpenRC, no kernel module loading and no real mount namespace.
- No FHS layout; paths must be patched at build time to the Termux prefix.
- A single-UID environment: every file is owned by the app UID, and `root` is
  either a faked UID inside proot or a real `su` on a rooted device.
- Android storage rules and SELinux apply on top of Linux semantics.

The platform is capable of a real development environment, servers, language
runtimes and graphical desktops, but it is not a replacement for a Linux host
when the workload needs kernel features.

## 3. Android platform pressure

Three platform behaviours dominate Termux reliability in 2026.

### Phantom process limit

Android 12 introduced a system-wide cap on forked child processes (default 32
across all apps) and kills processes that use excessive CPU. Termux shells,
proot containers and desktop sessions are all exposed. The visible symptom is
`[Process completed (signal 9) - press Enter]`.

Mitigations:

- Android 14+: enable **Developer options** and the **Disable child process
  restrictions** toggle.
- Android 12L/13: `adb shell settings put global settings_enable_monitor_phantom_procs false`
  (or the equivalent `root` command).
- Android 12: additionally raise `device_config activity_manager max_phantom_processes`
  after disabling device-config sync.
- Exempt Termux from battery optimisation. Consult `dontkillmyapp.com` for OEM
  behaviour.

The limit is not removable by Termux or proot. It is an Android policy.

### Storage model

Android 11+ scoped storage, SAF and the `Android/data` restrictions mean that
`/sdcard` is not a normal Linux filesystem. It is emulated, case-insensitive in
practice for many paths, mounted noexec in effect, and poor for symlinks or
large container trees. Termux-private storage is the correct home for `$PREFIX`,
`$HOME` and proot containers.

### Process lifetime and background execution

Android may kill background apps, restrict background activity starts, and
require the Draw Over Apps permission for some automation paths. Wake locks
(`termux-wake-lock`) and foreground notifications are the supported tools.
Termux:Boot and Tasker-based automation depend on the same exemptions.

## 4. Package ecosystem

Termux packages are Debian `.deb` files managed by `apt`, with the `pkg` wrapper.
The base repositories are:

- `main`: almost all CLI and library packages. The old `science` and `games`
  channels were merged here; remove `science-repo` and `game-repo` if present.
- `x11`: X11 stack, desktop environments, Termux:X11 package and GUI apps.
- `root`: packages that require a rooted device. Enable only on a rooted phone.
- `tur`: community packages and prebuilt wheels, enabled with `pkg install tur-repo`.

The default mirror is `packages.termux.dev`; Cloudflare and regional mirrors are
listed in the Termux wiki. `termux-change-repo` rewrites mirror selection, and
`termux-info` shows what is active. Download failures after months of uptime are
usually a stale mirror or expired metadata, not a problem with the package.

Package building uses the same `build-package.sh` tooling as upstream. Docker
with `ghcr.io/termux/package-builder` is the reproducible path. On-device builds
are supported for a subset of packages and are slow; `TERMUX_NO_CLEAN=true` is
required on Android. `termux-create-package` is the lightweight route for
packaging a few files without the full build system.

## 5. proot-distro v5

proot-distro v5 changes the mental model:

- Containers are created from **Docker/OCI images** or from local rootfs
  archives, not from distribution plugins.
- `proot-distro search` queries Docker Hub.
- `proot-distro install` accepts references such as `ubuntu:24.04`,
  `debian:12`, `alpine:3.21`, `fedora:44`, `ghcr.io/org/image:tag`, a local
  archive path, or an HTTP(S) URL.
- `proot-distro run` executes an image entrypoint, like `docker run`.
- `proot-distro build` builds an OCI image from a Dockerfile without a Docker
  daemon (with important namespace and BuildKit limitations).
- `proot-distro push` uploads a locally built image to a registry.
- `proot-distro ps` and `kill` manage detached sessions.
- `proot-distro copy` and `sync` move files in and out of containers.

State lives under `$PREFIX/var/lib/proot-distro/` on Termux. The OCI cache lives
under `$PREFIX/var/lib/proot-distro/cache`. Container rootfs, manifest, session
registry and locks are all documented in the skill. Legacy v4 containers at
`installed-rootfs/<name>` migrate automatically on first login.

The limitations are the same as ever: `ptrace` overhead, no real root, no
namespaces or cgroups, no systemd, no kernel modules, no nested proot and no
security isolation from the host.

## 6. Graphical stack

Two paths exist:

1. Run the desktop inside Termux from `x11-repo` (XFCE, LXQt, MATE, Openbox,
   i3, and others). Lighter integration, fewer packages, but some applications
   expect glibc or distro libraries.
2. Run the desktop inside a proot container (recommended for compatibility).
   Termux:X11 provides the display; `--shared-tmp` and `--shared-x11` connect
   the container to the host X socket; PulseAudio provides audio over loopback.

Termux:X11 is a real X server in an Android app, not VNC. It supports multiple
tagged displays, touch gestures, DPI overrides, legacy drawing and BGRA fixes.
The Android app and the Termux package must both be installed. A shared-UID APK
variant is available only for GitHub-signed Termux builds and keeps Android from
deprioritising the session when the X11 window is in front.

GPU acceleration is optional:

- VirGL (`virglrenderer-android`) is the broad compatibility route.
- Zink over Vulkan is faster on supported Adreno devices and requires matching
  Mesa/Zink packages, often from TUR.
- Turnip/Freedreno is device-specific and experimental.
- `llvmpipe` is the CPU fallback. Confirm the active renderer with `glxinfo -B`.

Audio uses PulseAudio in Termux with a loopback-only native protocol module; the
container points `PULSE_SERVER` at the host. Output ultimately goes through
Android audio, and microphone capture depends on Termux:API and permissions.

## 7. Android APIs

Termux:API exposes device features as command-line tools: battery, brightness,
torch, volume, vibration, wallpaper, camera, microphone, media playback, TTS,
speech recognition, location, sensors, SMS, call log, contacts, telephony,
clipboard, dialogs, toasts, notifications, sharing, downloads, Wi-Fi, USB,
fingerprint, NFC, infrared, SAF and job scheduling.

The app and package are separate. Android runtime permissions gate most calls,
and some features are device- or Android-version-dependent. Output is usually
JSON, which composes well with `jq` and shell automation.

## 8. Automation

Supported automation surfaces:

- Termux:Boot: scripts in `~/.termux/boot/`, executed in sorted order at boot.
- termux-services: runit supervision for long-running processes.
- `cronie` for classic cron, supervised by runit.
- `termux-job-scheduler` for Android JobScheduler integration.
- Termux:Widget: scripts in `~/.shortcuts/` and `~/.shortcuts/tasks`.
- Termux:Tasker and the `RUN_COMMAND` intent for external app triggers.
- Plain `am` intents for launching activities and broadcasts.

The recurring failure is environment mismatch: external triggers do not load the
full Termux shell, so scripts need absolute Termux shebangs or must be launched
through a shell that loads `LD_PRELOAD` and the Termux environment.

## 9. Security posture

Termux is a powerful local execution environment. The relevant risks are:

- Installing an APK or plugin from a different signing source.
- Granting `RUN_COMMAND`, storage or Draw Over Apps too broadly.
- Exposing `sshd` or a tunnel to an untrusted network.
- Treating proot as a sandbox and running untrusted images.
- Storing secrets on shared storage or in world-readable files.
- Blindly running install scripts from the internet.

The pack's security skill contains a checklist; the short version is: same
source for Termux and all plugins, keys instead of passwords for SSH, pin image
digests for containers you care about, bind only the paths a container needs,
and keep secrets in the app-private home directory with restrictive modes.

## 10. Common misinformation

- "Install Termux from Google Play." The Play builds are deprecated and have
  missing functionality. Use F-Droid or the GitHub releases.
- "`proot-distro install ubuntu` works like it used to." In v5 it is an image
  reference. Use `ubuntu:24.04` and read the v5 CLI.
- "proot gives you root." It fakes UID 0; real privileged operations fail.
- "You can run systemd in proot." Not supported; use direct processes or runit
  from Termux.
- "Termux is just a terminal." It is a package ecosystem, an Android API bridge
  and a container host.
- "More RAM fixes signal 9." The phantom process killer is a policy limit, not
  an out-of-memory condition.
- "Termux:X11 is VNC." It is a local X server with an Android display; VNC is a
  separate remote-desktop route.

## 11. Practical recommendations

1. Install Termux and every plugin from one source, preferably F-Droid.
2. Update packages, run `termux-setup-storage`, and exempt Termux from battery
   optimisation before doing real work.
3. Keep project files in `$HOME`; keep large containers in app-private storage.
4. Use proot-distro v5 image tags, not floating `latest`, for reproducibility.
5. For desktops, install the host X11 stack first, then the container desktop,
   then the launch script.
6. Add SSH keys and a non-default port before enabling remote access.
7. Add `termux-wake-lock` to long-running sessions and boot scripts.
8. Back up `$PREFIX` with `termux-backup`, `$HOME` separately, and each
   proot container with `proot-distro backup`.
9. Re-check Android restrictions after every OS upgrade.
10. Prefer documented primary sources over random install scripts.
