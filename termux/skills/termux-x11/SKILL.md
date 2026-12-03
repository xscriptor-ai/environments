---
name: termux-x11
description: Use when running X11 applications on Android through Termux:X11: installing the APK and termux-x11-nightly package, starting and stopping the display, -xstartup, display numbers, scaling and resolution, shared UID, logging, and connecting desktops or proot containers to the X server.
---

# Skill: termux-x11

Termux:X11 is an Android X server that displays X11 clients running in Termux or
in proot containers. It replaces VNC for GUI sessions on the same device.

Baseline: Termux:X11 is distributed as **nightly releases** only; there is no
stable versioned release. The client package is `termux-x11-nightly` from
`x11-repo`.

## Components

| Piece | Where | Purpose |
|---|---|---|
| Termux:X11 APK | GitHub nightly releases | Android display and input. |
| `termux-x11-nightly` package | `x11-repo` | `termux-x11` launcher command in Termux. |

Both are required. The APK alone cannot start a session; the package alone has no
display.

## Install

```sh
pkg install x11-repo
pkg install termux-x11-nightly
```

Install the APK from the official Termux:X11 nightly release page. Use the
`universal` or matching architecture APK. The APK must be signed compatibly with
the intended use:

- Standard Termux apps use the same shared UID `com.termux`.
- Termux:X11 GitHub builds are signed with a key that pairs with GitHub Termux
  builds.
- If Termux comes from F-Droid, use an X11 build that matches, or install the
  standalone variant as documented by the project.

Signature mismatches prevent the X11 app from starting or from sharing the display
socket.

## Start a session

```sh
termux-x11 :0 &
```

Then open the Termux:X11 app; it connects to display `:0`. To launch a client
directly, use `DISPLAY=:0` in the client environment.

Useful flags:

| Flag | Meaning |
|---|---|
| `:N` | Display number, default `:0`. |
| `-xstartup <cmd>` | Command run after the server starts. |
| `-dpi <n>` | Logical DPI. |
| `-screen <WxH>` | Initial geometry hint. |
| `-ac` | Disable access control (loopback use only). |
| `-noreset` | Do not reset when the last client exits. |
| `-listen tcp` | Listen on TCP (avoid unless needed). |

Example:

```sh
termux-x11 :0 -dpi 160 -xstartup "xfce4-session"
```

`-xstartup` is convenient but the server may not restart the session if the
desktop exits. For proot, prefer launching the desktop inside the container.

## Stop

```sh
pkill -f termux-x11
# or close the X11 app from the Android recents/last-app view
```

Killing the server ends all clients. Clients crash if the server disappears, so
stop cleanly when possible.

## Connect a proot container

Add both shared flags so the container can reach the display socket and temp
directory:

```sh
proot-distro login debian:12 \
  --shared-tmp --shared-x11 \
  -- env DISPLAY=:0 startxfce4
```

Inside the container, `DISPLAY` must be `:0` and the X11 socket must be under the
shared `/tmp/.X11-unix`. Without `--shared-x11`, no socket is visible.

## Resolution, scaling and input

- Termux:X11 has its own display settings (resolution, orientation, pointer
  capture, keyboard). Open the app's preferences while a session runs.
- Setting the desktop resolution to match the phone and increasing DPI makes UI
  usable; very small screens need larger DPI and a scaled window manager.
- The hardware keyboard and trackpad are forwarded. The on-screen keyboard can be
  toggled; some desktops also need `onboard` or a similar tool.
- Touch input maps to a pointer. Long-press and right-click behaviour is
  configurable in the X11 app.
- The Android back gesture does not close the session; use the app's controls.

## Audio

Termux:X11 does not carry audio. Use PulseAudio:

```sh
pkg install pulseaudio
pulseaudio --start --exit-idle-time=-1
```

In the container, set `PULSE_SERVER=127.0.0.1` and use a container-installed
PulseAudio client with the host server, or run the container's server with a
network module. See `termux-desktop`.

## GPU acceleration

The X server does not make the GPU available by itself. Options:

- `virglrenderer-android` on the Termux side plus a virgl-aware Mesa in the
  container.
- Zink on top of Vulkan with a compatible driver.
- llvmpipe software rendering as a fallback.

Check with `glxinfo -B`. See `termux-desktop`.

## Logs and debugging

```sh
termux-x11 :0 -dpi 160 > ~/x11.log 2>&1 &
tail -f ~/x11.log
```

Common failures:

| Symptom | Cause | Action |
|---|---|---|
| App connects then shows black screen | No session or wrong display | Start a window manager/desktop. |
| `unable to open display` | `DISPLAY` unset or server not started | Set `DISPLAY=:0`, check process. |
| Clients crash immediately | Missing toolkit libraries | Install the app's dependencies in the same prefix. |
| Container cannot connect | Missing `--shared-x11` | Relaunch with the flag. |
| Signature mismatch | APK and Termux keys differ | Use matching signed builds. |
| Very slow UI | Software rendering | Enable virgl or Zink; reduce effects. |

## Reference

See `references/flags-and-scaling.md` for flag details, socket layout, display
selection, DPI/scaling guidance and the full troubleshooting matrix.
