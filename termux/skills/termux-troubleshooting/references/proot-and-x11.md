# proot and X11 debugging

## proot not starting

Check in order:

1. `proot-distro --version` works.
2. `proot-distro list` shows the container.
3. The rootfs exists:
   `ls "$PREFIX/var/lib/proot-distro/containers/<name>"`.
4. Free space: `df -h "$PREFIX"`.
5. The architecture matches: `uname -m` vs image.
6. Logs: run with a shell to see the error:
   ```sh
   proot-distro login <name> -- /bin/sh -c 'echo ok'
   ```

Common errors:

| Error | Cause | Fix |
|---|---|---|
| `proot: Permission denied` | Unreadable host path, SELinux | Move rootfs to app-private storage |
| `exec format error` | Wrong arch | Use native image or emulator |
| `No such file or directory` (on a valid binary) | Missing interpreter/loader | Reinstall image; check arch |
| `Function not implemented` | Unsupported syscall | Avoid io_uring/newer syscalls |
| Hangs on login | Broken init or profile | `proot-distro reset <name>` |
| `Bad system call` | seccomp or unsupported syscall | Use a compatible binary |

## Container networking

```sh
# Inside the container
ip addr 2>/dev/null || ifconfig
cat /etc/resolv.conf
curl -v https://example.com
```

- DNS is often the first failure: check `/etc/resolv.conf`.
- Services binding to `127.0.0.1` only are not reachable from the host.
- Bind to `0.0.0.0` and test from Termux.
- `--redirect-ports` may be required.

## X11 black screen

Order of checks:

1. Server: `pgrep -af termux-x11`.
2. Display: `echo $DISPLAY`.
3. Socket: `ls /tmp/.X11-unix/`.
4. A trivial client: `DISPLAY=:0 xeyes`.
5. Window manager: is one running?
6. Proot flags: `--shared-tmp --shared-x11`.
7. APK compatibility: same signature family as Termux.
8. Logs: `~/x11.log`.

If `xeyes` works but the desktop is black:

- The desktop crashed. Run it in a terminal to see output.
- A compositor is failing; disable compositing.
- DPI or resolution is off-screen; reset display settings.

If `xeyes` fails with "cannot open display":

- The server is not running or the display number differs.
- `$TMPDIR` mismatch: the server and client use different temp paths.
- Proot did not share the socket.

## Container desktop

```sh
proot-distro login desk --user user --shared-tmp --shared-x11 -- \
  env DISPLAY=:0 PULSE_SERVER=127.0.0.1 \
  dbus-launch --exit-with-session startxfce4
```

Checklist:

- dbus installed in the container.
- Desktop packages installed.
- `DISPLAY` set.
- `PULSE_SERVER` set for audio.
- X server started before the login.
- Wake lock held.

## Audio debugging

```sh
pactl info
pactl list short sinks
pactl list short modules | grep native-protocol-tcp
paplay /usr/share/sounds/alsa/Front_Center.wav
```

- Host server must be running.
- TCP module loaded on loopback.
- `PULSE_SERVER=127.0.0.1` in the client.
- Container has the PulseAudio client library.

## GPU debugging

```sh
glxinfo -B
```

- `llvmpipe` means software.
- Start virgl server on the host.
- Set `MESA_LOADER_DRIVER_OVERRIDE=zink` to try Vulkan-backed GL.
- Install Mesa drivers in the container.

## Collecting a report

```sh
{
  termux-info
  uname -a
  proot-distro --version
  proot-distro list
  pgrep -af 'termux-x11|proot|pulseaudio'
  ls -l /tmp/.X11-unix
  logcat -d | grep -iE 'termux|proot' | tail -n 50
} > ~/termux-report.txt
```

Attach the report when asking for help; remove anything private first.
