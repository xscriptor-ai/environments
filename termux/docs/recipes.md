# Recipes

End-to-end workflows that combine the skills. All commands run in Termux unless
stated otherwise. Replace placeholder names and paths.

## 1. New device bootstrap

```sh
# Update the bootstrap packages.
pkg update -y && pkg upgrade -y

# Grant shared-storage access and create ~/storage symlinks.
termux-setup-storage

# Show mirrors, architecture and prefix information.
termux-info

# Keep the device from sleeping during long work (run per session or at boot).
termux-wake-lock

# Basic toolset.
pkg install -y git curl wget nano jq openssh termux-api
```

Checklist:

- Termux and every plugin come from the same source and signature.
- Battery optimisation is disabled for Termux.
- Android 14+: child-process restrictions are disabled in Developer options.
- Android 12/12L/13: the phantom-process setting is applied over adb or root.
- `echo $PREFIX` is `/data/data/com.termux/files/usr`.

## 2. Reproducible proot container

```sh
pkg install -y proot-distro

# Search then install a pinned image tag.
proot-distro search debian
proot-distro install debian:12 --name deb12

# Enter the container with shared temp and X11 sockets only when needed.
proot-distro login deb12 --shared-tmp --shared-x11

# Inside: update with the distribution package manager.
apt update && apt upgrade -y
```

Rules:

- Pin a tag or digest; `latest` can change between installs.
- Keep the container under `$PREFIX/var/lib/proot-distro/containers/`.
- Use `--name` for a stable local name when the image tag is long.
- Back up with `proot-distro backup deb12 -o deb12.tar.xz`.
- Restore with `proot-distro restore deb12 -i deb12.tar.xz`.

## 3. Desktop with Termux:X11 and XFCE

Host side:

```sh
pkg install -y x11-repo
pkg install -y termux-x11-nightly dbus pulseaudio virglrenderer-android
```

Container side (Debian example):

```sh
proot-distro install debian:12 --name deb-desktop
proot-distro login deb-desktop
apt update
apt install -y xfce4 xfce4-terminal xfce4-goodies dbus-x11 pulseaudio \
  pavucontrol mesa-utils libgl1-mesa-dri
passwd
adduser user
usermod -aG sudo user
exit
```

Launch script in Termux (`~/start-desktop.sh`):

```sh
#!/data/data/com.termux/files/usr/bin/bash
set -e

termux-wake-lock
virgl_test_server_android &
pulseaudio --start --exit-idle-time=-1
termux-x11 :0 -xstartup "dbus-launch --exit-with-session xfce4-session" &
sleep 2

proot-distro login deb-desktop --user user --shared-tmp --shared-x11 -- \
  bash -lc 'export DISPLAY=:0; export PULSE_SERVER=127.0.0.1; dbus-launch --exit-with-session startxfce4'
```

Verify the renderer inside the desktop with `glxinfo -B`. If it reports
`llvmpipe`, the GPU path is not active; see `termux-desktop` and
`termux-troubleshooting`.

## 4. SSH access on the LAN

```sh
pkg install -y openssh
passwd
sshd
whoami          # use this user name
ip addr         # find the device address
```

From another machine:

```sh
ssh -p 8022 user@192.0.2.10
```

Harden before exposing beyond the LAN:

```sh
mkdir -p ~/.ssh && chmod 700 ~/.ssh
# Add the client public key to ~/.ssh/authorized_keys, then:
chmod 600 ~/.ssh/authorized_keys
```

Use `termux-services` or Termux:Boot to keep `sshd` running, and `termux-wake-lock`
to keep the device awake. Do not port-forward `sshd` to the public internet
without keys, fail2ban-equivalent controls and a tunnel.

## 5. Reverse tunnel to a server

```sh
pkg install -y openssh autossh

# On the phone, forward a remote port to the local Termux sshd.
autossh -M 0 -N -o ExitOnForwardFailure=yes \
  -R 2222:localhost:8022 user@server.example.com
```

On the server: `ssh -p 2222 localhost`. Keep the session alive with
`termux-wake-lock`, a runit service or `autossh` itself.

## 6. Boot automation

Termux:Boot finds scripts in `~/.termux/boot/` and runs them in sorted order.

```sh
mkdir -p ~/.termux/boot
cat > ~/.termux/boot/10-services <<'EOF'
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
source /data/data/com.termux/files/usr/etc/profile.d/start-services.sh
EOF
chmod 700 ~/.termux/boot/10-services
```

For a custom supervised service, create `$PREFIX/var/service/<name>/run` and
`$PREFIX/var/service/<name>/log/run`; see `termux-services`.

## 7. Scheduled job

Classic cron:

```sh
pkg install -y cronie termux-services
sv-enable crond
crontab -e
# Example: every day at 03:00
# 0 3 * * * /data/data/com.termux/files/home/bin/nightly.sh >> ~/nightly.log 2>&1
```

Android JobScheduler (survives app restarts and respects Doze):

```sh
termux-job-scheduler --script ~/bin/nightly.sh --period-ms 86400000 --persisted true
```

## 8. Termux:API automation

```sh
pkg install -y termux-api jq

# Battery and notification.
termux-battery-status | jq .
termux-notification --title "Job finished" --content "Backup completed" --id 42

# Location and SMS.
termux-location -p network
termux-sms-send -n "+15551234567" "Backup complete"

# Camera and microphone.
termux-camera-photo -c 0 ~/storage/dcim/photo.jpg
termux-microphone-record -f ~/storage/music/note.m4a -l 10
```

Remember the Termux:API app must be installed and permissions granted.

## 9. Backup and restore

```sh
# Prefix (packages and configuration), not $HOME.
termux-backup ~/termux-prefix.tar.xz

# Home directory separately.
tar -C "$HOME" -cJf ~/termux-home.tar.xz .

# Containers.
proot-distro backup deb12 -o ~/deb12.tar.xz
```

Restore on a fresh installation:

```sh
termux-restore ~/termux-prefix.tar.xz
tar -C "$HOME" -xJf ~/termux-home.tar.xz
proot-distro restore deb12 -i ~/deb12.tar.xz
```

Test the restore path before you need it. `termux-restore` replaces the prefix
and is destructive.

## 10. Container image from a Dockerfile

```sh
mkdir -p ~/images/tool && cd ~/images/tool
cat > Dockerfile <<'EOF'
FROM alpine:3.21
RUN apk add --no-cache python3 py3-pip
COPY app.py /app/app.py
WORKDIR /app
CMD ["python3", "app.py"]
EOF

proot-distro build -t tool:1.0 --install-as tool .
proot-distro run tool
```

BuildKit-only features (`RUN --mount`, `COPY --link`, `RUN --network`) are not
supported. `RUN` executes under proot, without namespaces.
