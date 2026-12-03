# Desktops, dbus and audio

## Choosing a desktop

| Need | Recommendation |
|---|---|
| Fast, familiar, well-supported on phones | XFCE |
| Very light Qt desktop | LXQt |
| Minimal manual window management | Openbox + tint2 |
| Traditional GTK layout | MATE |
| Maximum compatibility, tolerant of weight | GNOME (container only) |
| Full KDE experience | Plasma (container, GPU strongly advised) |

Inside Termux proper, only lightweight X11 apps are realistic. Full desktops
belong in a container.

## XFCE setup (container)

```sh
apt update
apt install -y xfce4 xfce4-goodies xfce4-terminal \
  dbus-x11 pulseaudio pavucontrol mousepad
```

Start with:

```sh
dbus-launch --exit-with-session startxfce4
```

Useful components:

- `xfce4-panel`: taskbar and launcher.
- `xfce4-settings-manager`: display, keyboard, appearance.
- `thunar`: file manager.
- `xfce4-power-manager`: may conflict with Android power management; disable its
  suspend/hibernate actions.

Scale: set Settings, Appearance, Fonts DPI, and Settings, Display. On small
screens, increase panel size and use a single-row layout.

## LXQt setup (container)

```sh
apt install -y lxqt lxqt-session qterminal dbus-x11 pulseaudio pavucontrol
```

Start:

```sh
dbus-launch --exit-with-session startlxqt
```

LXQt is lighter than XFCE and uses Qt. Configure scaling with
`QT_SCALE_FACTOR` and the LXQt appearance settings. Use `pcmanfm-qt` or `qterminal`
for files and terminal.

## Openbox + tint2 (minimal)

```sh
apt install -y openbox tint2 xterm dbus-x11
```

`~/.config/openbox/autostart`:

```sh
tint2 &
```

`~/.config/tint2/tint2rc` controls the panel. This is a good base for a phone UI
when you want to control every component.

## dbus details

`dbus-launch` prints environment variables; `--exit-with-session` ties the bus to
the session. Persistent buses can be started manually:

```sh
eval "$(dbus-launch --sh-syntax)"
```

Without a bus:

- Settings daemons fail to register.
- Notification daemons do not appear.
- Some portals and file managers lose features.
- `xfce4-session` may complain and retry.

Inside proot, dbus sockets live under the container's `/tmp` or `$XDG_RUNTIME_DIR`.
With `--shared-tmp`, they share the host temp directory; be aware that two
sessions can collide on socket names.

## PulseAudio

### Host server

```sh
pkg install pulseaudio
pulseaudio --start --exit-idle-time=-1
pactl info
pactl list short sinks
```

`--exit-idle-time=-1` keeps the server alive when idle, which matters when the
container connects and disconnects.

### Container client

```sh
apt install -y pulseaudio pavucontrol
export PULSE_SERVER=127.0.0.1
pactl info
```

The host server must accept TCP on loopback. If it does not:

- Confirm the host server is running.
- Check `pactl list modules` for `module-native-protocol-tcp`.
- Load it if needed: `pactl load-module module-native-protocol-tcp auth-ip-acl=127.0.0.1`.
- Ensure no firewall on the device blocks loopback (rare).

Alternative: run the container's PulseAudio server and route to the host via a
tunnel or `module-tunnel-sink`. This is more complex and usually unnecessary.

### Audio latency

- Increase buffer size for Bluetooth.
- Prefer hardware decoding where available.
- Software mixing on a phone can crackle under load; keep one audio client.

## App compatibility notes

| App class | Works | Notes |
|---|---|---|
| GTK3 apps | Usually | May need `GDK_SCALE`. |
| Qt5/Qt6 apps | Usually | Use `QT_SCALE_FACTOR`; some need `QT_QPA_PLATFORM=xcb`. |
| Electron | Sometimes | Heavy; needs GPU or it is slow. |
| Java GUI | Sometimes | Needs a JRE built for the container arch. |
| Browsers | Partial | Firefox works; Chromium is heavy. |
| Games | Rare | Most need GPU and audio tuning. |
| Wine | Experimental | Requires 32-bit multilib and is slow. |

## Clipboard

X11 clipboard is separate from the Android clipboard. Bridge tools exist but are
not part of the default stack. Manage expectations: copy/paste between Android
and the desktop is not automatic.

## Session scripts

A robust start script:

```sh
#!/data/data/com.termux/files/usr/bin/bash
set -e
termux-wake-lock
virgl_test_server_android &
pulseaudio --start --exit-idle-time=-1
termux-x11 :0 -dpi 200 &
sleep 2
proot-distro login desk --user user --shared-tmp --shared-x11 -- \
  env DISPLAY=:0 PULSE_SERVER=127.0.0.1 \
  dbus-launch --exit-with-session startxfce4
termux-wake-unlock
```

Stop script:

```sh
pkill -f startxfce4 || true
pkill -f termux-x11 || true
pulseaudio --kill || true
pkill -f virgl_test_server_android || true
termux-wake-unlock
```
