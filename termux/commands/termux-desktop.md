---
description: Build a Termux:X11 desktop session, verify rendering and audio, and produce start and stop scripts.
agent: termux-desktop
---

# Termux Desktop

Set up a graphical session with Termux:X11.

Chosen desktop or container name if provided: `$ARGUMENTS`

## Steps

1. Install host components.

   ```sh
   pkg install x11-repo
   pkg install termux-x11-nightly pulseaudio virglrenderer-android dbus
   ```

2. Confirm or install a container desktop (recommended).

   ```sh
   proot-distro install debian:12 --name desk
   proot-distro login desk -- apt update
   proot-distro login desk -- apt install -y xfce4 xfce4-goodies dbus-x11 pulseaudio pavucontrol mesa-utils
   ```

3. Start the server and clients.

   ```sh
   termux-x11 :0 -dpi 200 &
   pulseaudio --start --exit-idle-time=-1
   proot-distro login desk --user user --shared-tmp --shared-x11 -- \
     env DISPLAY=:0 PULSE_SERVER=127.0.0.1 \
     dbus-launch --exit-with-session startxfce4
   ```

4. Verify.

   ```sh
   glxinfo -B
   pactl info
   ```

5. Write `~/start-desktop.sh` and `~/stop-desktop.sh` with the verified commands.

6. Report renderer (virgl/Zink/llvmpipe), audio status and any missing pieces.

## Rules

- Start the X server before the desktop.
- Use `--shared-tmp --shared-x11` for the container.
- Keep a software fallback.
- Do not expose X11 over TCP.
