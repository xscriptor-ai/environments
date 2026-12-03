---
name: termux-desktop
description: Use when building a graphical desktop on Android with Termux: choosing between desktops inside Termux and inside a proot container, installing XFCE/LXQt or a window manager, wiring dbus, PulseAudio audio and Termux:X11, enabling virgl/Zink/llvmpipe GPU acceleration, and keeping a session usable on a phone. Focused on the desktop stack, not the X server itself.
---

# Skill: termux-desktop

Assemble a usable graphical session. The X server is covered by `termux-x11`;
this skill covers the desktop, audio, dbus, GPU and session lifecycle.

## Architecture choices

Three viable layouts:

| Layout | Desktop lives in | Pros | Cons |
|---|---|---|---|
| Termux-native | Termux prefix | Fewer layers; light | Many desktops lack Android-compatible packages; library gaps |
| Container desktop | proot container | Full distro packages; reliable | Extra layer; shared X11/tmp needed |
| Remote | Another machine over SSH/VNC | Best performance | Needs a server |

For a full desktop (XFCE, LXQt, GNOME, KDE), the **container desktop** is the
recommended path. It has access to the distribution's complete package set and
avoids bionic/glibc mismatches.

## Recommended stack (container desktop)

Host (Termux):

```sh
pkg install x11-repo
pkg install termux-x11-nightly pulseaudio virglrenderer-android dbus
```

Container (Debian example):

```sh
proot-distro install debian:12 --name desk
proot-distro login desk
apt update
apt install -y xfce4 xfce4-goodies dbus-x11 pulseaudio pavucontrol \
  mesa-utils libgl1-mesa-dri
adduser user
usermod -aG sudo user
exit
```

Launch:

```sh
termux-x11 :0 -dpi 200 &
pulseaudio --start --exit-idle-time=-1
proot-distro login desk --user user --shared-tmp --shared-x11 -- \
  env DISPLAY=:0 PULSE_SERVER=127.0.0.1 \
  dbus-launch --exit-with-session startxfce4
```

## Desktop options

| Desktop | Weight | Notes |
|---|---|---|
| XFCE | Medium | Good balance; panels, settings, file manager. |
| LXQt | Light | Qt-based; fast; fewer dependencies than KDE. |
| LXDE | Light | GTK2-era; minimal. |
| Openbox/Tint2 | Very light | Manual composition; good for tiling-like workflows. |
| MATE | Medium | Traditional layout. |
| GNOME | Heavy | Needs systemd-adjacent services; poor fit without GPU. |
| KDE Plasma | Heavy | Works partially; many services expect a full session. |

For phones, XFCE or LXQt is the pragmatic default.

## dbus

Many desktops need a session bus:

```sh
export $(dbus-launch)
```

or launch the session through `dbus-launch --exit-with-session <wm>`. Without
dbus, settings daemons, notification daemons and some file managers misbehave.
Inside proot, install `dbus-x11` in the container; the host `dbus` package alone
is not enough.

## Audio with PulseAudio

PulseAudio is the practical audio path.

Host:

```sh
pkg install pulseaudio
pulseaudio --start --exit-idle-time=-1
```

In the container:

```sh
apt install -y pulseaudio pavucontrol
export PULSE_SERVER=127.0.0.1
```

Options:

- Run the container client against the host server via TCP on loopback.
- Or run a container server configured to use the host sink through a module.
- Test with `paplay /usr/share/sounds/...` or `speaker-test`.

Troubleshooting:

| Symptom | Cause | Fix |
|---|---|---|
| No sink | Server not started | `pulseaudio --start`, check `pactl info`. |
| Connection refused | `PULSE_SERVER` wrong or TCP disabled | Set `127.0.0.1`, enable the module. |
| Crackling | Buffer/CPU | Increase latency, reduce effects, use software decoding. |
| No audio in proot | Host server not reachable | Use `--shared-tmp` and loopback TCP. |

Android may route audio to the speaker; Bluetooth and headset routing depend on
Android's audio policy.

## GPU acceleration

`glxinfo -B` inside the session tells the truth. Three layers:

### virglrenderer (baseline)

Host:

```sh
pkg install virglrenderer-android
virgl_test_server_android &
```

Container: install Mesa with virgl support and use a GL-capable app. virgl
translates GL to the host GPU through a virtual renderer. It is the most
compatible accelerated path on many devices.

### Zink (Vulkan-backed GL)

Zink runs OpenGL on top of Vulkan. It works best on Adreno GPUs with a Vulkan
driver. Set `MESA_LOADER_DRIVER_OVERRIDE=zink` (and often
`GALLIUM_DRIVER=zink`) in the session. Test with `glxinfo -B`.

### Turnip (experimental)

Turnip is an open-source Vulkan driver for Adreno. It is experimental and
device/kernel-dependent. Expect breakage; keep a software fallback.

### llvmpipe (fallback)

Software rendering always works but is slow. Use it to prove the rest of the
stack, then enable acceleration.

Verify:

```sh
glxinfo -B | grep -E 'OpenGL renderer|OpenGL version'
```

If the renderer is `llvmpipe`, acceleration is not active.

## Session lifecycle

- Acquire `termux-wake-lock` before starting the session.
- Keep the Termux notification visible; Android is less likely to kill it.
- Disable battery optimisation for Termux.
- On Android 12-13, address the phantom process killer for heavy sessions.
- Start the X server, PulseAudio, then the desktop in that order.
- Provide a stop script that kills the desktop, PulseAudio and the X server.

## Performance tips

- Use a light desktop and disable compositing.
- Match the X resolution to the panel; do not supersample on software rendering.
- Avoid Electron and browser-heavy apps unless acceleration works.
- Disable animations and transparency.
- Limit background daemons.

## References

- `references/desktops-and-audio.md`: desktop-specific setup, dbus details,
  PulseAudio routing and app compatibility notes.
- `references/gpu-acceleration.md`: virgl, Zink, Turnip, llvmpipe, driver
  overrides, verification and per-GPU notes.
