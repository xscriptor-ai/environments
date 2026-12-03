# Flags, sockets and scaling

## Command surface

`termux-x11` wraps the Android X server. It is a thin launcher; most display
settings live in the X11 app.

```
termux-x11 [DISPLAY] [options] [-- command args]
```

## Flags

| Flag | Effect |
|---|---|
| `:N` | X display number. Default `:0`. Socket at `/tmp/.X11-unix/XN`. |
| `-xstartup <cmd>` | Run `<cmd>` as the initial client. |
| `-dpi <n>` | Report logical DPI to clients. Typical phone values 160-320. |
| `-screen <WxH>` | Initial screen size hint. |
| `-ac` | Disable access control. Safe only for local sessions. |
| `-noreset` | Keep the server after the last client disconnects. |
| `-listen <proto>` | Enable TCP (`tcp`) or unix. Unix is the default and safer. |
| `-nolisten <proto>` | Disable a protocol. |
| `-geometry <WxH>` | Alias for screen geometry in some builds. |
| `-bs` | Disable backing store. |
| `-wr` | Allow clients to resize the root window. |
| `-extension <name>` | Enable/disable an X extension. |

Display numbers allow multiple servers only if resources permit; a phone normally
runs one.

## Socket layout

- Unix socket: `/tmp/.X11-unix/X0` for `:0`.
- Lock file: `/tmp/.X0-lock`.
- `$TMPDIR` is `$PREFIX/tmp`; the server and clients must agree on the same temp
  directory.

For proot, `--shared-tmp` mounts the host `$TMPDIR` at the container's `/tmp`.
Without it, the container's `/tmp/.X11-unix` is empty and the client cannot
connect. `--shared-x11` is the dedicated helper that shares the X11 socket path.

## DPI and scaling

There are three separate scales:

1. **Android display scale** in the X11 app (how the X surface maps to pixels).
2. **X logical DPI** passed to clients with `-dpi`.
3. **Desktop toolkit scale factors** (GTK `GDK_SCALE`, Qt `QT_SCALE_FACTOR`,
   Xfce `Xft.dpi`).

A phone at 1080x2400 with `-dpi 160` produces tiny UI. Practical starting points:

- `-dpi 200` to `-dpi 280` for a phone.
- Set GTK: `gsettings set org.gnome.desktop.interface text-scaling-factor 1.25`.
- Set Qt: `QT_SCALE_FACTOR=1.25` or use Qt's high-DPI defaults.
- Set X resources: `Xft.dpi: 200`.

Over-scaling causes clipping and huge pointer arrows. Increase the X11 app's
display resolution or change desktop layout before raising DPI further.

## Resolution and orientation

- Prefer the native panel resolution in the X11 app to avoid blur.
- For very high-resolution phones, a lower internal resolution plus upscaling can
  improve performance on software rendering.
- Rotation changes the X geometry; some window managers handle it better if the
  session is restarted after an orientation change.

## Window managers and desktop choices

Lightweight options for phones:

- `xfwm4` with the XFCE panel.
- `openbox` plus `tint2`.
- `lxqt` with Openbox.
- `i3` or `sway`-like tiling is possible for X11 only via i3; sway is Wayland.

Heavy desktops (GNOME, KDE Plasma) can run but are slow without GPU acceleration
and need more packages.

## Startup patterns

Direct:

```sh
termux-x11 :0 -dpi 200 -xstartup "xfce4-session"
```

Delayed client:

```sh
termux-x11 :0 -dpi 200 -noreset &
sleep 2
DISPLAY=:0 startxfce4 &
```

Proot:

```sh
termux-x11 :0 -dpi 200 &
sleep 2
proot-distro login debian:12 --shared-tmp --shared-x11 \
  -- env DISPLAY=:0 dbus-launch --exit-with-session startxfce4
```

## Troubleshooting matrix

| Symptom | Check |
|---|---|
| X11 app says cannot connect | Is `termux-x11 :0` running? Is the display number the same? |
| Black screen | Is a WM/desktop started? Run `xterm` manually. |
| `Authorization required` | Start with `-ac` for local testing, then fix `xauth`. |
| Container cannot connect | `--shared-tmp --shared-x11`; `ls /tmp/.X11-unix` inside. |
| Clients exit at once | Install missing libs; run from a terminal to see the error. |
| Wrong DPI | Adjust `-dpi` and toolkit scale. |
| Touch pointer offset | Check X11 app pointer settings and display scaling. |
| Session dies when app backgrounded | Android killed Termux; use wake lock. |
| Audio missing | Start PulseAudio; set `PULSE_SERVER`. |

## Security

- Keep the server on unix sockets; do not use `-listen tcp` on untrusted networks.
- `-ac` disables access control. Use it only for local loops.
- A proot container with shared X11 can inject input into the session. Treat the
  container as trusted.
