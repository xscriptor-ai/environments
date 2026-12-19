# 06 — Local testing and validation matrix

All testing is local: remote CI is prohibited (workflows are
`workflow_dispatch` only and not a dependency). Local matrix script:
`scripts/ci-release-matrix.sh`.

## Baseline host checks

```bash
cd /home/x/Documents/kernel
source scripts/env.sh
cargo test --workspace --offline
cargo clippy --workspace --all-targets --offline -- -D warnings
cargo clippy -p kernel --target x86_64-unknown-uefi --features uefi \
  --bin kernel-uefi --offline -- -D warnings
cargo fmt --check
cargo check -p kernel --target x86_64-unknown-none
cargo xtask image --release --offline
```

Aliases: `cargo xtask check`, `cargo xtask test`, `cargo xtask clippy`.
Latest reference counts (2026-12-17): workspace green (kernel 940, kernel-fs
340, kernel-abi 45, ext4-ro 31 tests as of that date; recheck output). Do not
use `--all-features` on the workspace.

Sub-crate quick checks:
`cargo test -p kernel-abi --offline`, `-p kernel-core`, `-p kernel-fs`,
`-p kernel-net`, `-p kernel-gfx`, `-p kernel-drivers`, `-p kernel-libs`,
`-p kernel-tests` as applicable; use `--manifest-path` for a crate if other
workspace members are broken.

## Builds

- Bare-metal kernel: `cargo build -p kernel --target x86_64-unknown-none --release`
  (check/clippy same target).
- UEFI stub: `cargo build -p kernel --target x86_64-unknown-uefi --features uefi --bin kernel-uefi`
  or `cargo xtask uefi [--release] [--offline]`; artifact
  `target/x86_64-unknown-uefi/<debug|release>/kernel-uefi.efi`.
- Image/ESP: `cargo xtask image [--release] [--offline]`; `run`, `screenshot`
  need QEMU + OVMF. If `repos/kernel-tests/userland/` fixtures changed:
  `bash repos/kernel-tests/userland/build.sh` to rebuild
  `userland/build/initramfs.cpio` before image.
- Distribution: `cargo xtask dist [--release] [--with-kbi] [--out DIR]`.

## QEMU smokes (ESP prepared)

Run from workspace root; logs go to `target/kernel-tests/` unless overridden.

```bash
bash repos/kernel-tests/qemu/boot-smoke.sh esp
bash repos/kernel-tests/qemu/matrix-smoke.sh
python3 repos/kernel-tests/qemu/kma-smoke.py esp
python3 repos/kernel-tests/qemu/filemap-smoke.py esp
python3 repos/kernel-tests/qemu/pty-smoke.py esp
python3 repos/kernel-tests/qemu/ptyjob-smoke.py esp
python3 repos/kernel-tests/qemu/mesa-smoke.py esp
python3 repos/kernel-tests/qemu/wayland-smoke.py esp
python3 repos/kernel-tests/qemu/sandbox-smoke.py esp
python3 repos/kernel-tests/qemu/high-smoke.py esp
python3 repos/kernel-tests/qemu/tpm-smoke.py esp
python3 repos/kernel-tests/qemu/secureboot-smoke.py esp
# network/xpm historical smokes: dhcp-smoke, tcp-server-smoke, xpm-smoke,
# xpm-net-smoke, xpm-aur-smoke, tls-smoke, gpg-smoke, fsmeta/9p, nvme, xhci,
# e1000e, iommu/AML, preempt/fpu/job/dyn/bash/pty/pthread/partition/net,
# drm/gpu/compositor/input/interactive/screenshot, ash/signal/poll
```

Focused matrix example:

```bash
SMP=1 KMA=1 NVME=1 XHCI=1 E1000E=1 IOMMU=1 TIMEOUT=90 \
  bash repos/kernel-tests/qemu/matrix-smoke.sh
```

Smoke variables/markers and fixture requirements are in
`repos/kernel-tests/qemu/README.md`. Some steps are skipped with a warning if
a fixture is missing; others (e.g. `fsmeta`, `9p`) fail without their fixture.
Defaults to know: `F6_SYSTEMD_SHIM=0`, `WAYLAND_SMOKE_SHIM=0` (shims no longer
needed); `mesa-smoke` expects llvmpipe; `wayland-smoke` checks `WLCHK` lines
(logind, seat, user-manager, user-bus, weston-headless, wayland-info,
wl-shm, ...).

## F6 / systemd / installed image

Use the **release** image (`cargo xtask image --release --offline`); debug is
~3x slower and misses timeouts.

```bash
# F6 container smoke (multi-user, release, KVM)
F6_SYSTEMD=1 ROOTFS_BUS=virtio TIMEOUT=300 ACCEL=kvm \
  SERIAL_LOG=cache/f6/logs/f6-int-rel.log \
  python3 repos/kernel-tests/qemu/f6-rootfs-smoke.py esp

# F6 no-container with serial login
F6_SYSTEMD_NOCONTAINER=1 ROOTFS_BUS=virtio TIMEOUT=900 ACCEL=kvm \
  SERIAL_LOG=cache/f6/logs/f6-nocontainer.log \
  python3 repos/kernel-tests/qemu/f6-rootfs-smoke.py esp
```

Wait for `Reached target Multi-User System`, `Started Serial Getty on ttyS0`,
login prompt, shell. Reference logs: `cache/f6/logs/f6-wave7-check.log`,
`f6-final-container.log`, `f6-wave3-login.log`, `f6-clean.log`,
`mesa-clean.log`, `wayland-clean.log`, `f6-login-probe-2.log`,
`f6-nocontainer-2.log`, `f6-int-rel-9.log`.

Interactive lab VM (ignored by git, under `cache/vm`):
`cd /home/x/Documents/kernel && cache/vm/run-vm.sh` (QEMU/KVM + OVMF,
rootfs Arch/systemd on ext4 `/dev/vda`, overlay `cache/vm/rootfs.qcow2`,
autologin root on ttyS0, `--fresh` resets overlay/vars, exit with `Ctrl-]`).
After kernel rebuild copy `esp/EFI/BOOT/BOOTX64.EFI` to
`cache/vm/esp/EFI/BOOT/`. For graphical test boot: `-display gtk -serial stdio`.

Installed image E2E (from 2026-12-17):
- Offline install profile `core` (~210 packages) using `cache/offline-repo`
  + local Kavrion repo; logs `cache/live-test/install-e2e.log`,
  `install-test-serial.log`; installed disk boots via
  systemd-boot -> KBI -> kernel -> init -> ext4 by UUID -> systemd
  multi-user in ~28 s (`final4-serial.log`).
- Autoinstall with `cidata` ext4 + `x-install.env` passed in ~58 s
  (`auto-e2e.log`).
- Target artifact `cache/live-test/install-target.qcow2`,
  `cache/live-test/target.qcow2`.
- Network check in guest: `eth0` `10.0.2.15/24`, route via `10.0.2.2`,
  NetworkManager connected, `ip a`/`ip route`, HTTP/TCP to host gateway.

## Packaging / installer checks

```bash
bash repos/kernel-packaging/tests/run.sh          # syntax, initramfs, sync, installer, policy, guards
bash repos/kernel-packaging/tools/build-packages.sh  # .xp packages + local repo
X_DRY=1 X_INSTALL_JSON=/tmp/x-install.json bash repos/kernel-packaging/installer/install.sh
# ISO (host needs mkarchiso + root, currently pending real validation)
bash repos/kernel-packaging/iso/build-iso.sh
```

`sb-sign-test` may be skipped without signing tools. The lab Ed25519 key is
not for production.

## xpm / xpkg checks

```bash
scripts/repo-cargo.sh xpm test -p xpm-core -p xpm --offline
scripts/repo-cargo.sh xpm build -p xpm --release --offline
scripts/repo-cargo.sh xpkg test --offline
```

Historical references: xpm 572 tests, xpkg 327 tests green; repo local
sync/install verified (see HANDOFF).

## Debugging and evidence rules

- Prefer release builds for any boot > ~1 min or F6; debug kernel/lab
  timeouts are misleading.
- Capture serial logs with the smoke's `SERIAL_LOG=`; keep logs under
  `cache/f6/logs/` or `cache/live-test/`, never in `repos/`.
- Search logs for: `Reached target`, `Startup finished in`, `Started .*Getty`,
  `kernel: enosys`, `failed`, `panic`, `oops`, `taint`, `old-kernel`.
- TCG vs KVM: KVM is much faster; TCG needed where host lacks KVM or for
  reproducibility. Some smokes (`tpm-smoke`, `secureboot-smoke`) use OVMF +
  swtpm.
- Report: command run, profile (release/debug), accel (KVM/TCG), timeout,
  log path, markers seen, timings, failures/benign warnings. Never claim green
  without evidence.
- For ABI bugs, attach a minimal reproducer + compare with host Linux where
  possible; for kernel regressions, bisect mentally across waves using
  HANDOFF/SESSION-LOG and the last known-good log.
