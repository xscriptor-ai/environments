# Scarlet dossier

Snapshot: 2026-12-18. Repo: https://github.com/petitstrawberry/Scarlet ·
Site: http://scarlet-os.org · License: MIT · Stars: 89 · Active (pushed
2026-12-18) · Default branch: `dev` · Version: 1.0.1 "Akane".

## What it is

A Rust operating system kernel and its reference distribution: native
userland, drivers, and bundles composed into bootable images. Targets AArch64
and RISC-V 64, with **user-mode kernel** support (builds as an ordinary
program for Apple Silicon macOS, iOS and AArch64 Linux, running the same
userland/desktop there). Experimental hardware projects: Apple Silicon,
Qualcomm SC7180 Chromebook (CoachZ rev3/Trogdor), Nintendo Switch (Erista/
Tegra210 via Hekate).

## Architecture and multi-ABI model

- Each ABI's syscalls are translated onto the **same kernel objects**: native
  Scarlet ABI, Linux ABI (partial but actively used for Buildroot/BusyBox, GUI
  and service workloads), xv6 RISC-V 64. All ABIs share one VFS, one network
  and one desktop, with no VM boundary between them.
- Binary format detection selects the ABI implementation. ABI compatibility
  translates OS interfaces; it does not emulate CPU instructions.
- Linux userland: `full` AArch64 image carries a Debian userspace; RISC-V uses
  Buildroot.
- Kernel services: shared filesystems/namespaces, networking, static or
  loadable modules (`docs/modules/lsm.md`), device/media support (VirtIO,
  display presentation, audio, video decode with per-app codec bundles).
- **SHV**, a Type-2 hypervisor: native VMM + Linux `/dev/kvm` compatibility
  layer so unmodified Firecracker, crosvm and kvmtool run on Scarlet.
- Tooling: Scarlet SDK `cargo scarlet` configures projects and composes
  kernels, modules, apps and reusable bundles into bootable images.
- Containers: `scbox` pulls OCI images (Docker Hub etc.) and runs them;
  macOS variant runs Linux containers without a VM (`nix run .#scbox -- run
  -it alpine sh`).
- Unikernels: `uni-scarlet` links one application with only kernel parts it
  uses.

## Desktop and Wayland bridge

- Native desktop: **Scarlet Window System (SWS)** + native apps using
  ScarletUI and SWS (virtual desktops, workspace overview, app launcher,
  Files, Terminal, Clock, Video Player, Boxcraft; screenshot in README).
- **Wayland bridge** (`docs/graphics/wayland-bridge.md`): a userspace
  compatibility compositor. A Linux Wayland client sees an ordinary Wayland
  socket; the bridge translates surface/window-management/input/presentation
  ops to SWS IPC:

  ```text
  Wayland client <-> /tmp/wayland-0 <-> wayland-bridge <-> /tmp/sws.sock <-> SWS
  ```

  Bridge and SWS stay separate processes: protocol translation, Linux
  compatibility and untrusted client parsing live in the bridge; workspace
  policy, input ownership, composition and display scheduling stay in SWS.
  Each accepted Wayland connection owns independent protocol state + SWS
  extension connection.
- Implemented pieces documented: wire framing, registry/globals, wl_surface
  pending/committed state, xdg_surface/xdg_toplevel, wl_shm pools/buffers,
  keyboard/pointer translation, outputs (`zxdg_output_manager_v1` v1–3,
  logical geometry = physical / integer scale, `wl_output.done`), self-
  contained US XKB keymap from evdev keycodes, regions, `wl_callback.done`
  paced by SWS `FRAME_DONE`, buffer release lifecycle (`EXTENSION_BUFFER_
  OBJECTS` v9, monotonic connection-scoped resource ids, commit serials,
  bounded damage lists, double-buffered commit semantics). Wine clients work
  through it.
- Limits noted: only US physical keyboard layout selectable; other layouts
  not yet; bridge is a compatibility path for Linux clients, not a replacement
  for SWS.

## Boot / run / build

All it takes is Nix: `nix run .#new-disk-aarch64-limine-full` then
`nix run .#run-aarch64-limine-full`; RISC-V 64 and other projects from the
Nix dev shell (`docs/development/README.md`). Limine boot.

## Lessons for Kavrion

- If a native compositor/display server ever exists, a **userspace Wayland
  bridge** cleanly isolates Wayland protocol complexity from the privileged
  display server. Kavrion's current policy (run stock Wayland compositors via
  generic Linux DRM/input/logind interfaces) is simpler and already validated
  by the generic smoke.
- Multi-ABI translation onto shared kernel objects is a clean model if Kavrion
  ever adds a native ABI or xv6-style ABI; for now Linux ABI is the contract.
- Strong precedent for container/hypervisor integrations (`/dev/kvm` compat,
  OCI `scbox`) and user-mode kernel testing (macOS/iOS host) as an alternate
  validation strategy.
- MIT license: attribution-friendly; check LICENSE/NOTICE for any reuse.

## Sources

- https://github.com/petitstrawberry/Scarlet
- `docs/graphics/wayland-bridge.md`, `docs/abi/README.md`,
  `docs/kernel/README.md`, `docs/architecture/distro-model.md`,
  `docs/abi/linux/status.md`, `docs/hypervisor/README.md`,
  `docs/architecture/user-mode-kernel.md`
- http://scarlet-os.org

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Kernel is a `no_std` **library crate** (`kernel/Cargo.toml`); per-board BSP packages under `projects/<board-target>/{bsp,init,...}`; separate `scarlet-sdk`'s `cargo-scarlet` generates `.scarlet/scarlet-modules`; features select ABI modules (`abi-linux`, `abi-android`, `abi-xv6`; native always), `hypervisor` (SHV), `hosted`, `unikernel`, `profiler`, `sync-debug`, `linux-boot`.
- `kernel/src`: `abi/{linux (60),android,scarlet,xv6}`, `arch/{aarch64,riscv}`, `boot/{limine,fdt_memory}`, `device/` (107 files: manager, lifecycle, events, gpu/graphics, input, pci, usb, wifi, bluetooth, power...), `drivers/` (81), `fs/` (vfs_v2), `object/` (29: handles/capabilities), `mem/`, `vm/`, `sched/`, `task/`, `executor/`, `sync/`, `interrupt/`, `ipc/`, `initcall/` (registry), `lsm/` (loadable modules), `shield/`, `hypervisor/` (SHV), `syscall/` (`syscall_table!` typed dispatch), `hosted/`, `unikernel/`.
- `user/{bin,lib,std-bin,targets,tests,containers,...}`; `bundles/{base,desktop (542),debian,android,buildroot,containers,full*}`, `modules/loadable`, `guest_tests/`, `tests/` (clipboard, desktop apps, bluetooth), `projects/*` BSPs.
- Patterns: multi-ABI over shared kernel objects; features as build-time composition; initcall registry; common code calls unified `crate::arch` (no arch cfg scattered); `syscall_table!` typed entries for unikernel direct syscalls; BSP/SDK split; userspace `wayland-bridge` compositor isolating protocol parsing from SWS; SHV hypervisor with Linux `/dev/kvm` compat; OCI `scbox`; user-mode kernel hosted build.
