# 04 — Boot, packaging, installer and ISO

Sources: `kernel-meta/docs/04-boot-y-firmware.md`,
`14-build-tooling-y-packaging.md`, `15-integracion-arch-y-x.md`,
`21-xpm-requisitos-kernel.md`, `23-integracion-arch-xpm.md`,
`24-abi-modulos-kavrion.md`, `25-kavrion-kernel-policy.md`,
`kernel-packaging/docs/{instalador-y-iso,build-e-instalacion}.md`,
`kernel/docs/build-y-pruebas.md`, `HANDOFF.md`.

## Boot chain (implemented)

1. **UEFI stub** (`repos/kernel/src/bin/uefi.rs`, feature `uefi`, target
   `x86_64-unknown-uefi`): only allowed external crate `uefi = "=0.42.0"`,
   vendored. Captures `LoadOptions` (UTF-16LE/ASCII, 512 B) into boot info;
   `kernel/src/init.rs` publishes `/proc/cmdline`; `kernel-boot` defines boot
   info/cmdline structures; `kernel-core/src/arch/x86_64` does paging/IRQ/
   timers/APs/ACPI.
2. **ESP / image**: `cargo xtask uefi` builds
   `target/x86_64-unknown-uefi/<profile>/kernel-uefi.efi`; `cargo xtask image`
   builds UEFI + copies `esp/EFI/BOOT/BOOTX64.EFI` + ensures
   `initramfs.cpio` on ESP; `cargo xtask run` / `screenshot` launch QEMU/OVMF.
   `--release` selects release profile; **use release for F6**.
3. **Official initramfs** (`repos/kernel-packaging/initramfs/`): freestanding
   `init.c`, `init.ld`, `build.sh`; resolves `root=`/UUID/LABEL or scans ext4
   block devices (DT_BLK), mounts root RW, mounts
   proc/sysfs/cgroup2/devtmpfs/devpts/shm/run, copies `/etc/resolv.conf` from
   initramfs to `/mnt/etc/resolv.conf`, builds NULL-terminated argv, execs
   systemd. `PKGBUILD` uses `cargo xtask uefi` + initramfs build; packaging
   tests compile the initramfs.
4. **Booting an installed system**: GPT with ESP FAT32 + ext4 root; KBI
   (Kavrion Boot Image, ADR-0026; UKI discarded) deployed with `systemd-boot`
   and entry/cmdline (`root=UUID=...`). `x kernel sync` builds KBI + entry
   (`repos/kernel-packaging/scripts/x-kernel-sync.sh`, requires mounted vfat
   ESP or `X_KERNEL_ESP_DIR`); `x kernel list/info/update`.
5. **systemd 262** as PID 1 reaches `multi-user.target`, `getty@tty1` +
   `serial-getty@ttyS0` login, zsh; branding in
   `/etc/os-release`, `/usr/lib/os-release`, `/etc/issue`, patched systemd
   `262.2-1-kavr`; `systemd-hwdb-update.service` is masked in installer
   because hwdb is pregenerated (`/etc/udev/hwdb.bin`), timer
   `archlinux-keyring-wkd-sync` removed.

## kernel-packaging layout

`repos/kernel-packaging/`:
- `PKGBUILD`, `kavrion-kernel-policy` package files:
  `kavrion-kernel` provides `linux`; `kavrion-kernel-policy` carries the
  decoupled TOML policy applied by xpm; `kavrion-kernel-headers` /
  `linux-firmware` / DKMS rules per policy profile (`kavrion` default,
  `arch-compat` optional). Read `25-kavrion-kernel-policy.md` and
  `docs/instalador-y-iso.md` before editing policy fields.
- `initramfs/` official init.
- `installer/`: `xinstall` configurator, `install.sh`, `autoinstall.sh`,
  `validate.sh` (`validate_target`: packages, executables, kernel layout,
  identity, locale/timezone, user/sudoers/groups/skel, services,
  NetworkManager, WiFi, systemd-boot/KBI/entry/cmdline/initramfs; aborts
  before `KAVRION_INSTALL_DONE`), `login.sh`, `network_setup`,
  `x-install.env`, `x-install.json`.
- `scripts/`: ported X Linux `x` CLI and provisioning phases (no Linux
  modules/DKMS); `x kernel sync/list/info/update`; `X_ENABLE_NETWORKMANAGER`
  legacy opt-in was superseded by default NetworkManager (opt-out via JSON
  `"networkmanager":"yes"` / env `KAVRION_ENABLE_NETWORKMANAGER=0`).
- `iso/`: mkarchiso profile, GRUB config, autoinstall, `build-iso.sh`.
- `tools/build-packages.sh`: `xpkg kavrion kernel`, builds policy/scripts/
  xpm/xpkg and local repo `cache/kavrion-repo/repo/` (`kavrion.db`,
  `kavrion.files`, 5 `.xp` packages).
- `tests/run.sh`: syntax, initramfs, kernel-sync-test, installer-test,
  policy, guard tests; sb-sign-test skipped without tools.

Install contract highlights: GPT ESP + ext4 root (no LUKS/btrfs); profiles
`core`/`full`; desktop optional; `systemd-boot` + KBI; rejects pacman as
backend (xpm official); writes fstab only for `/tmp` (kernel has no vfat);
autoinstall requires `kavrion.auto=1`/`xauto=1` + `cidata` volume/JSON and
fails non-zero if requested without them; NetworkManager enabled by default;
user `x` (uid 1000) groups wheel/video/render/input/audio, sudoers, locale,
timezone; zsh login.

E2E validated in QEMU/OVMF offline with local Arch repo
(`cache/offline-repo`) + Kavrion repo: profile `core` (~210 packages
resolved, 36 mandatory), install ~46–58 s, target boots to multi-user ~28 s,
`eth0` DHCP works, validation passes; logs in `cache/live-test/`
(`install-e2e.log`, `auto-e2e.log`, `install-test-serial.log`,
`final4-serial.log`), images `cache/live-test/install-target.qcow2`,
`target.qcow2`.

## xpm / xpkg integration rules

- Checkouts: `repos/xpm` and `repos/xpkg` on branch
  `feature/kavrion-kernel`, ignored by root workspace and commented out in
  `scripts/repos.list`; enable lines only if needed.
- Never run plain cargo in those checkouts; use
  `scripts/repo-cargo.sh <xpm|xpkg> <subcommand>`.
- Do not restructure xpm/xpkg: Kavrion logic lives in dedicated modules and
  `kavrion ...` commands and thin hooks; `XPM_KAVRION=1` opt-in; do not mix
  changes across repos; no commits/pushes without explicit authorization.
- External X Linux reference checkouts: `/home/x/github/equislinux/scripts`
  (x CLI/generations), `xgen`, `x` (ISO profile).
- Publication of signed `[x]` repo is owner-managed; release signing keys
  are undecided; the lab Ed25519 key is for lab only.

## ISO (pending real build)

`bash repos/kernel-packaging/iso/build-iso.sh` requires host `mkarchiso` and
root. The profile exists; building the real ISO and validating interactive +
autoinstall from the medium is pending. Size estimates: release
`BOOTX64.EFI` ~4.6 MiB, lab initramfs ~20.1 MiB, VM initramfs ~13 KB,
rootfs lab ~1.1 GiB used, sources tarball ~1.9 MiB, ISO estimate
~450–650 MiB squashfs xz (can shrink with a trimmed rootfs). `full` profile
and desktop E2E are not validated offline (offline repo covers `core`).

## xtask and distribution

From workspace root after `source scripts/env.sh`:
- `cargo xtask check|test|clippy` aliases for workspace host checks.
- `cargo xtask uefi [--release] [--offline]`.
- `cargo xtask image [--release] [--offline]`, `run`, `screenshot`.
- `cargo xtask dist [--release] [--with-kbi] [--out DIR]`: writes
  `dist/kavrion-kernel-src-<pkgver>.tar.zst` (or `.tar.gz`), `SHA256SUMS`,
  `dist/README`; source distribution, not signed release. Wiring a
  reproducible `source=()` in `PKGBUILD` from this tarball and clean chroot
  remain pending.

## Gotchas

- `xtask uefi` does not update `esp/`; `xtask image` does. Re-copy
  `esp/EFI/BOOT/BOOTX64.EFI` to `cache/vm/esp/EFI/BOOT/` for the interactive
  VM if it exists.
- Debug images are too slow for F6 (timeout 900 s); always test the release
  image for boot/login.
- `systemd-boot`/KBI validation needs `root=UUID=...`; `x-kernel-sync.sh`
  requires a vfat ESP mount or `X_KERNEL_ESP_DIR`.
- Do not add modules/DKMS assumptions to scripts: Kavrion has no Linux
  modules; KMA modules are its own ABI.
- Keep `installer/validate.sh` strict: silent provisioning failures are a
  regression; `KAVRION_INSTALL_DONE` must only appear after validation.
- Signing keys, secrets and real release publishing are owner decisions.
