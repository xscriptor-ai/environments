# Kernel source structures and module maps

Snapshot: 2026-12-18. Derived from repository trees fetched via GitHub API
(`git/trees/<branch>?recursive=1`) and design docs present in each repo. File
counts are approximate and only meant to show where weight lives. This is a
map of *where things are*, not a full file inventory. Mirrored in the installable
skill as `references/11-kernel-structures.md`.

## Quick comparison

| Kernel | Unit of composition | Where the kernel lives | Where pure/testable logic lives | Where userland lives | Where drivers live |
|---|---|---|---|---|---|
| **Kavrion** | Workspace of 13 component repos + `libs/*` + `vendor/` | `repos/kernel/src` + `repos/kernel-{abi,boot,core,drivers,fs,gfx,libs,net,user}` | `libs/ext4-ro`, `libs/free-list-alloc`, host `#[cfg(test)]` in crates | `repos/kernel-tests/userland`, `repos/kernel-packaging` (initramfs, scripts, installer, ISO) | `repos/kernel/src/{virtio_*,nvme,tpm,drm,input}`, `repos/kernel-drivers`, `repos/kernel-gfx` |
| **Ferrix** | One Cargo workspace + per-ABI Linux workspaces + xtask | `src/kernel/` (4 crates by rings + `extensions/`) | `src/lib/{proto,kernel,platform,fs,network,drivers,init,log,crypto}` | `src/user/{system/{native,linux},apps}`, `src/tests`, `tools/` | Kernel enumerates buses only; drivers are ring-3 processes under `src/user/system/native/drivers/` |
| **Ferrite** | Root workspace with `kernel/`, `loader/`, `vdso/`, `tests/`, `tools/`, `third_party/` | `kernel/src` | `tools/ferrite-model` (Loom/Kani), host tests in `tests/` | `ferrite-userland` companion repo (PKGBUILDs, labwc) | In-kernel `kernel/src/{nvme,net,usb,sound,drm,nvidia,nv_rs}` |
| **Rux** | One kernel crate + userspace/test/scripts/build/toolchain dirs | `kernel/src` (557 files, ~413k lines) | `kernel/verify` (Kani/loom models), `kernel/src/tests`, `test/` guest probes, `userspace/` | `userspace/` (mrsh, toybox, LTP, probes, tools) | `kernel/src/drivers/` (virtio, drm, gpu, input, intc, blk, loop, ashmem) |
| **Zinnia (Rust)** | Cargo workspace: kernel crate + driver crates + `bindings/uacpi` | `kernel/src` | host tests in kernel/drivers crates; `tools/` upstream | own `bootstrap` repo (xbps-like distro, Weston/XFCE) | `drivers/{block,fs,net,usb,video,common}` as ELF shared libs loaded by `kernel/src/module.rs` |
| **Asterinas** | Root workspace: `kernel/{core,comps,libs}` + `distro/` + `book/` + OSDK | `kernel/core/src` + `kernel/comps/*` | `kernel/libs/*` (20 crates), `kernel/core/src` unit tests, OSDK `ktest` | `distro/aster_nixos_installer`, `distro/etc_nixos`, `distro/iso_image`; apps from Nix | `kernel/comps/{drm,i8042,simpledrm,uart}` + `kernel/core/src/{device,driver}` + `kernel/libs/*` |
| **Scarlet** | Kernel library crate + per-board BSP projects + bundles + modules | `kernel/src` (no_std lib crate) | `kernel/hosted`, `guest_tests`, `tests/`, `kernel/src/*/tests` | `user/{bin,lib,std-bin,targets,tests,...}`, `bundles/*`, `projects/*` | `kernel/src/{device,drivers,initcall}` (in-kernel) + userspace services; loadable modules under `modules/loadable` |
| **justOS** | Make-driven repo: `boot/`, `system/`, `apps/`, `rootfs/`, `tools/`, `scripts/` | `system/kernel/src` | `system/libs` (259 files), `scripts/linux` tests | `system/apps`, `apps/`, `rootfs/{system,usr,store,...}` | `system/drivers/*` (30+ crates: virtio*, nvme, ahci, usb, net, audio, display) |
| **Moss** | Workspace: root crate, `libkernel`, `moss-macros`, `usertest` | `src/{arch,memory,sched,process,fs,net,drivers,sync,...}` | `libkernel/src` (arch-independent, feature-gated) + `usertest` | Alpine rootfs image `moss.img` | `src/drivers` in kernel (ramdisk, virtio, etc.) |
| **StarryOS** | Root + `kernel/` crate + `make/` + `scripts/`; org component crates | `kernel/src/{config,file,mm,pseudofs,syscall,task}` | guest tests via scripts/CI | Alpine rootfs (`make rootfs`) | drivers via ArceOS components |
| **SaeOS** | Workspace: `kernel/`, `shared/`, `tools/`, `userspace/`, `initramfs/` | `kernel/src` (arch, boot, collections, crypto, drivers, exec, fs, ...) | `shared/{crypto,elf,vdso-abi}`, `tools/{host-tests,kani-*}`, `kernel/src/boot_test` | `userspace/{init,getty,login,sh,coreutils,ldso,sshd,...}` | `kernel/src/drivers/*` (virtio, pci, fb, hda/ac97, seat, vt, tty, xhci, vfio) |
| **DragonOS** | Root + `kernel/` with ~24 internal crates + `build-scripts/` | `kernel/src` (arch, bpf, cgroup, driver, fs, mm, net, process, sched...) | `kernel/crates/*` (ext4, smoltcp fork, slabmalloc, kprobe, macros, etc.) | Ubuntu 24.04 rootfs / Docker / Cube Sandbox | `kernel/src/driver/*` + `kernel/crates` |
| **vibeOS** | Workspace: `kernel/`, `boot/efi`, `libs/*` (22), `user/*`, `xtask` | `kernel/src/{arch,console,drivers,dtb,fs,irq,mm,net,object,proc,...}` | `libs/*` pure Rust (`gfx`, `crypto`, `tls`, `fs`, `net`, `wm`, ...) | `user/*` programs, `assets` | `kernel/src/drivers/{pci,virtio,block,display,input,net,lfb,rtc,...}` |
| **OchraOS** | Workspace: `frame/` (unsafe TCB), `kernel/`, `fs/ext4`, `journal/`, `userspace/`, `xtask/` | `kernel/src/{block,fs,selftest,syscall,tty,vfs}` | `kernel/src/selftest`, `fs/ext4/fuzz`, `xtask` | `userspace/` (stage 3 only) | in-kernel `block`, `drivers` planned |
| **FreeTNU** | Root + `kernel/`, `userland/`, `rootfs/`, `boot/`, `tools/` | `kernel/src/{arch,drivers,fs,mm,net,proc,syscall}` | no separate lib; userland own tools | `userland/` + `rootfs/` packages (universev2) | `kernel/src/drivers` |

## Kavrion (project map)

Workspace `/home/x/Documents/kernel`: repo `kavrion/workspace` (root Cargo,
scripts, docs) composing independent repos under `repos/` and `libs/`.

- `repos/kernel` (composer + services): `src/syscall/{fs,fs_extra,misc_extra,net,time,xattr,namespace,numbers.rs,mount_api.rs}`,
  `src/process/{cred,file_caps,mm,pending,seccomp,uts,vma,wait}`, `src/fd/{char,mount,ops,tests}`,
  `src/vfs/{namespace,permissions,tests}`, `src/drm/{backend,file,ioctl,virtio}`,
  `src/input/queue`, `src/net`, `src/gfx`, `src/page_cache/{global,tests}`,
  `src/nvme`, `src/tpm`, `src/virtio_blk`, `src/virtio_gpu`, `src/virtio_net`,
  `src/dynamic`, `src/exec`, `src/bin/uefi.rs`.
- `repos/kernel-abi`: syscall numbers, structs, errno, flags, `src/identity.rs`.
- `repos/kernel-boot`: boot info/cmdline types.
- `repos/kernel-core/src`: `arch/x86_64` (clock/TSC, IRQ, MMU), `kma` (+tests), `user_space` (+tests).
- `repos/kernel-fs/src`: `vfs`, `ext4_fs` (`dir_cache`, `inode_cache`, `MountContext`),
  `tmpfs`, `devfs`, `devpts`, `procfs`, `sysfs`, `cgroup2`, `overlay`, `ninep`, `mount`.
- `repos/kernel-net/src`: `stack` (+`tcp`), `unix`, `netlink` (+`route`).
- `repos/kernel-gfx/src`: `drm/{uapi,mock}`, `compositor` (test compositor).
- `repos/kernel-drivers`: PCIe/virtio/NVMe/xHCI/NIC/ACPI-AML; `repos/kernel-libs`: KMA support (subcrate `kma`).
- `repos/kernel-user`: user ABI; `repos/kernel-tools`: std host tools.
- `repos/kernel-packaging`: `initramfs/`, `installer/`, `iso/`, `scripts/`, `tools/`, `tests/`, PKGBUILD/policy, docs.
- `repos/kernel-tests`: host tests, `userland/` fixtures (`build.sh`), `qemu/` smokes and README.
- `libs/ext4-ro`, `libs/free-list-alloc`: independent `no_std` crates with host tests.
- `vendor/`: vendored crates (`uefi = 0.42.0` only exception).
- `cache/`: lab artifacts (`f6/`, `vm/`, `live-test/`, `offline-repo/`, `live-root/`) ignored by git.

## Ferrix

Top level from `docs/LAYOUT.md`: `src/`, `tools/`, `docs/`, `assets/`; root
Cargo workspace includes `src/boot/`, `src/kernel/`, `src/lib/`,
`src/user/system/native/`, `tools/common/xtask/`. Linux-ABI user programs
(`src/user/system/linux/*`), `src/tests/*`, and `tools/vendor/*` are separate
workspaces built by xtask. Only `src/boot/*` and `src/kernel/*` are freestanding.

- `src/kernel/`: four crates along the certified item's rings —
  `ferrix-kernel-core` (`core/`), `ferrix-kernel-item` (`item/`),
  `ferrix-kernel-load` (Linux personality, `extensions/personality/linux/`),
  `ferrix-kernel-raised-checks` (`checks/`). `src/kernel/src/`:
  `arch/<isa>/` (traps, context switch, signal frames, AP bring-up, timer,
  interrupt controller, speculation defences; `arch/arm_common/`), `platform/<vendor>/<soc>/`
  (`google/gs201`, `st/stm32mp1`; vendor = DT compatible prefix), `discovery/`
  (ACPI/FDT/PCI parsers + devmgr handoff), `mm/`, `sched/`, `object/` (42 files),
  `mm/` (objects/VMOs/VMAs), `iommu/`, `smp/`, `sync`, `syscall/`,
  `extensions/personality/linux/src/interfaces/` (block_ring, display, render,
  input, audio, logctl, net_ring — kernel ends of ring-3 driver protocols),
  `extensions/<group>/<name>/` optional crates (settings, board, device,
  personality, fixture). `#[cfg(target_arch)]` appears only under
  `src/kernel/src/arch/`; `#[path]` banned (checked by
  `tools/common/check/check-crate-layering.sh`).
- `src/lib/` (architecture-neutral host-testable logic; the only code
  `cargo test`, Miri and fuzzers reach; no lib may depend on kernel/loader):
  `proto/` (linux-abi, errno, native-abi, native, bootinfo, devmgr-proto,
  drvupdate-proto, blkring, netring, displayctl, renderctl, inputctl, sndctl,
  logctl, auth-proto, pkg, splash), `kernel/` (frame, heap, kmem, paging, vma,
  sched, sync, objects, cgroup-model, fallible, crng, seccomp, ustack, vdso, qr,
  fbtext), `platform/` (acpi, fdt, description, pci, elf), `fs/{btrfs,common}`
  (btrfs format/write/vfs/mkfs; vfs, block, partition, cpio, procfs, sysfs,
  cgroupfs), `network/` (net, netwire, nettcp, netlink), `drivers/<function>/<name>`
  (virtio core + block/net/display/gpu/input/usb/sound/console/security drivers),
  `init/` (svc, restart, svc-proto), `log/`, `crypto/` (argon2).
- `src/boot/common/uefi` (`ferrix-boot` x86-64/AArch64/ARMv7-A),
  `src/boot/vendor/google/pixel7`, `src/boot/common/bios` (experimental GRUB
  Multiboot2 bridge).
- `src/user/system/native/{rt,driver,drivers/<function>/<name>,platform,...}`;
  `src/user/system/linux/` (ferrousli, zinc shell, apps, compositor `hyprix`,
  X server `yserver`, etc. — 1043 files).
- `src/tests/*` (container, exit-regions, fuzz, linux-rows, loom, mce*,
  msync, netprobe, pipe-bench, procfs, quarantine, releasechain, reserve,
  seccomp, shm, stall, ... each its own crate); `tools/common/{check,xtask,data,...}`;
  `.claude/skills/` and `AGENTS.md`/`CLAUDE.md` for agent governance;
  `docs/` ~100 design/certification documents.

## Ferrite

Root workspace: `kernel/`, `loader/` (`x86_64-unknown-uefi`, `uefi-rs` +
`ruzstd`; reads kernel ELF + optional `.zst` initramfs, captures memory map/
ACPI RSDP/GOP, ExitBootServices, enters PVH trampoline), `vdso/` (shared TSC
scale page; clock_gettime/gettimeofday/time/getcpu/getrandom), `tests/{abi,
sound,bench,shell,cuda,nvrs,kexec,glibc,py}`, `tools/ferrite-model` (Loom
models + Kani/CBMC proofs), `third_party/smoltcp`, `scripts/`, `bench/`,
`docs/{ARCHITECTURE,ROADMAP,TESTING,BENCHMARKS}.md`, `docs/research/` (26 notes).

`kernel/src/`: `arch/{boot,cpu,gdt,smp,syscall,trap}.rs`, `mm/{frame,heap,
paging,uaccess,vm/,vmalloc}.rs`, `task/` (9 files), `syscall/` (11), `uapi/`
(typed Linux x86_64 ABI structs/constants), `fs/{ext4/3,jbd2,tmpfs,proc,fat32,
fuse,inotify,locks,pipe,mod}.rs`, `net/{inet,netlink,nic,igc,virtio_net,
netconsole,mod}.rs`, `nvme/{mod,policy,policy_tests}.rs`, `drm/{mod,
simpledrm}.rs` + `drm_sync.rs` (top-level per docs; syncobj timelines),
`sound/` (8), `usb/` (7), `sync/`, `nvidia/` (20 files: OpenRM/NVKMS/nvidia-drm
OS layer, `drm_nv/`), `nv_rs/` (5: clean-room `no_std` nvdriver adapter).
Kernel entry is unified PVH; zero UEFI runtime code inside kernel.

## Rux

Top-level: `kernel/` (kernel crate + `safety-tests`, `verify`, `vendor/minicov`,
`configs`), `userspace/` (mrsh, toybox, linux-ltp, kselftest, probes tarball +
extract.sh, fio/geekbench/lmbench/stress tools, `tools/unsafe-meter`, `ci/`),
`test/` (guest C probes pbench/fsfuzz + suite dirs ubuntu-gnome, ltpscan,
stressng, kselftest...), `scripts/` (probe extraction, test runners, perf-gate,
unsafe gate, coverage), `toolchain/` (self-built musl cross toolchains),
`build/`, `docs/` (architecture/ 27, development/ 32, test/ 42, archive/ 63,
progress), `AGENTS.md`, `Kernel.toml` -> `kernel/src/config.rs`, `Makefile`.

`kernel/src` map (557 files, 412,716 lines; percentages from official "Code
layout" page, main 5469a3927, 2026-12-08): `fs/` 82k lines / 20.1% (ext4 12
files: allocator, checksums, directories, extents, htree read/write, journal;
jbd2; VFS; dcache; page_cache; bio/buffer; procfs/sysfs/debugfs/tracefs/tmpfs/
hmdfs; pipe; xattr; inotify; locks), `arch/` 52k / 12.8% (`riscv64`,
`x86_64`, `aarch64`: boot, trap, mm, cpu, uaccess, ipi; x86_64 adds MPK/PAT),
`syscall/` 40k / 9.8% (349 asm-generic numbers, x86_64 native translation,
typed copy_in/copy_out), `drivers/` 26k / 6.4% (virtio blk/net/gpu/input + PCI
transport, blkdev, interrupt controllers apic/plic/gicv3/clint, gpu/drm, input
evdev/ps2, rtc, loop, watchdog, ashmem), `tests/` 25k / 6.2% (in-guest 2,601
riscv64 / 2,414 x86_64 cases), `mm/` 22k / 5.5% (memblock, buddy, pcp, slab,
small_alloc magazine, page fault, VMA, page cache, kswapd/vmscan, rmap, swap,
compaction, hugepage, vmap_stack, vdso), `sync/` 22k / 5.4% (spinlocks/rwlocks/
handoff mutex/`rt_mutex` PI, futex with PI, condvar, seqlock, tree RCU, percpu,
typed lock keys D-11), `net/` 21.6k / 5.3% (SkBuff, eth, arp, ipv4/icmp/defrag,
ipv6, route, udp, tcp + timers, unix, netlink, raw), `debug/` 19k / 4.7%,
`ipc/` 18.8k / 4.6% (binder 10,704 lines, SysV sem/msg/shm, POSIX MQ, keys),
`process/` 18.4k / 4.5%, `sched/` 16.2k / 4.0% (global run queue, stop/deadline/
rt/fair/idle, cgroup), top-level ~16 files 15.8k / 3.9%, `trace/` 10.7k / 2.6%,
`bpf/` 4k / 1.0%, `interrupt/` 3.2k, `perf/` 2.9k, `timer/` 2k, and `safety/`,
`io_uring/`, `security/`, `percpu/`, `module/` ~4.7k total. `kernel/verify` is
30k lines outside kernel/src. Layering is defined by longest-prefix-match in
`docs/architecture/kernel-layers.md`; default bucket is safest.

## Zinnia (Rust `main` branch)

Root workspace: `Cargo.toml`, `kernel/`, `drivers/`, `bindings/uacpi`,
`toolchain/{x86_64,aarch64,riscv64gc,loongarch64}-kernel.json`, `.cargo/`,
`.github/workflows`, `rust-toolchain.toml`. Kernel built as a shared library
to make modular drivers work (custom soft-float target with shared-lib
support, nightly `-Z json-target-spec`).

`kernel/src/`: `arch/{x86_64: asm,consts,cpu,executor,irq,mod,sched,system/
{acpi,apic,fred,gdt,hpet,idt,ps2,rtc,serial,smp,tsc,virt}, riscv64}`,
`boot/{limine,initgraph,mod}.rs`, `device/{acpi,block,bio,gpt,partition,ram,
cmdline,devctl,drm/{mod,modes,object,plainfb},dt,fbcon/{color,mod,parser,
term,unicode,tables,builtin_font.bin},input,memfiles,kmsg,net/{dev,interface,l2,...},
pci,serial,tty,usb,vt}`, `irq/{lock,mod}.rs`, `memory/{bump,cache,iovec,
pmm,slab,stack,user,view,virt/{...}}`, `posix/{errno,resource,utsname}`,
`process/{itimer,signal,task,mod}`, `sched/mod.rs`, `syscall/{numbers,memory,
process,signal,socket,system,vfs,module}.rs`, `uapi/{access,archctl,drm/
{mod,virtgpu},input,...}`, `module.rs`, `clock.rs`, `cmdline.rs`.
`drivers/` crates: `block/{nvme,virtio_blk}`, `common/virtio`, `fs/ext2`,
`net/{igc,virtio_net}`, `usb/xhci`, `video/{virtio_gpu}`, `module.ld`,
`build.rs`; `bindings/uacpi` (uACPI binding crate, submodule).

## Asterinas

Root workspace: `Cargo.toml`, `Components.toml`, `OSDK.toml`, `Makefile`,
`kernel/{core,comps,libs,src}`, `distro/{aster_nixos_installer,etc_nixos,
iso_image,nixpkgs.nix,cachix}`, `book/src` (259 files), `.agents/skills`
(57 files) + `.claude/skills`, `AGENTS.md`/`CLAUDE.md`/`CODEOWNERS`,
`docs` in book. Kernel is OSDK-managed with `kernel/core` (main kernel crate)
and component crates.

`kernel/core/src/`: `arch/{x86,arm,riscv,loongarch}`,
`device/{evdev,fb,mem,misc,model,pty,registry,tty}`, `driver/`,
`events/{epoll,event_file,events,io_events,observer,subject}` (observer/subject
event model), `fs/{file,fs_impls (164 files: ext4, overlayfs, procfs, sysfs,
tmpfs, ...), vfs, pipe, initramfs, rootfs, thread_info, utils}`,
`ipc/{ipc_ids,ipc_ns,semaphore}`, `net/{iface,route,socket (103 files),uts_ns}`,
`process/{clone,credentials,execve,exit,kill,namespace,pid_file,pid_table,
posix_thread,process,process_filter,process_vm,program_loader,rlimit,signal,
stats,status,sync,task_set,term_status}`, plus VM/thread/scheduler modules
(see tree). `kernel/comps/`: `drm` (32 files), `i8042`, `simpledrm`, `uart`.
`kernel/libs/` (20 crates): `aster-bigtcp`, `aster-fuse`, `aster-rights` +
`aster-rights-proc` (rights capability macros), `aster-util`,
`atomic-integer-wrapper`, `comp-sys`, `cpio-decoder`, `device-id`, `dma-pool`,
`fdt-util`, `io-util`, `jhash`, `keyable-arc`, `logo-ascii-art`, `ring-buffer`,
`short-vis-path`, `sparse-id-alloc`, `typeflags` + `typeflags-util`, `xarray`.

## Scarlet

Kernel is the `scarlet` **library crate** (`kernel/Cargo.toml`, `no_std`);
BSP projects under `projects/<board-target>/` own the executable, target
config, linker script, image recipe and runner. The separate `scarlet-sdk`
repo's `cargo-scarlet` generates `.scarlet/scarlet-modules` linking kernel +
enabled static modules to the BSP. Features select ABI modules
(`abi-linux`, `abi-android`, `abi-xv6`; Scarlet native always built),
`hypervisor` (SHV), `profiler`, `sync-debug`, `linux-boot`, `hosted`,
`unikernel` (mutually exclusive with hosted), `unikernel-scheduler`.

`kernel/src/`: `abi/{linux (60 files), android, scarlet, xv6, mod.rs}`,
`arch/{aarch64 (49), riscv (45), cpu_features, task_context, user_context}`,
`boot/{limine,fdt_memory}`, `device/` (107 files: `audio, block, bluetooth,
char, clk, cpufreq, devfreq, dma, events, fdt, gpio, gpu (21), graphics (9),
hid, i2c, input, iommu, lifecycle, mailbox, manager, mmc, network, nvmem, pci,
phy, pinctrl, platform, power, power_supply, remoteproc, reset, sensor, spi,
thermal, usb, video, watchdog, wireless`), `drivers/` (81: block, clk, cpufreq,
display, gpio, graphics...), `environment/`, `executor/`, `fs/` (50:
`vfs_v2`, namespaces, ...), `hosted/`, `hypervisor/` (SHV), `initcall/`
(registry), `interrupt/`, `ipc/`, `library/`, `lsm/` (loadable modules),
`mem/`, `network/` (27), `object/` (29: handles/resource capabilities),
`random/`, `sched/` (4), `shield/` (13), `sync/` (19), `syscall/` (2:
`syscall_table!` typed dispatch), `system_power/`, `task/`, `time/`, `traits/`,
`unikernel/`, `vm/`. `user/`: `bin` (107), `lib` (556), `std-bin` (205),
targets, `tests`, `containers`, `scarlet-ld`, video_player, vulkan demos, etc.
`bundles/`: `base` (1365), `desktop` (542), `debian`, `android`, `buildroot`,
`containers`, `myrica`, `full*`; `modules/loadable` (LSM test), `guest_tests/`,
`tests/` (clipboard-protocol, desktop-apps, bluetooth...), `projects/*` BSPs.

## justOS

Root: `Makefile`, `rust-toolchain.toml`, `boot/{bios,uefi}`, `system/{kernel,
drivers,libs,apps,store,linux}`, `apps/`, `rootfs/{etc,home,store,system,usr}`,
`scripts/` (incl. `scripts/linux/*` ABI tests, `test-wayland.sh`, `gui*`),
`tools/{justtool,linux/debroot.py}`, `docs/{architettura,compat,gui,driver,
design/*}.md`.

`system/kernel/src/`: `arch/{apic,cpu,gdt,idt,pic,pit,smp,syscall}`, `acpi/
{aml,ec,gpe,i2c,power,sleep}`, `bt/{a2dp,classic,crypto,gatt,hid,l2cap,mod,
sdp,smp}`, `console/{cp437,fb,font,serial,vga}`, `dev/*`, `driver/{api,elf}`,
`fs/`, `gui/{apps,desktop,cursor,dnd,gfx,icons,installer,...}`, `linux/`
(compat translation: `calls,mm,fd,drm,inotify,itimer,binder,ashmem,...`), plus
`sysupdate`, etc. `system/drivers/` separate crates (each ~4 files): `ac97,
ahci, ata, bochsvga, btusb, cirrus, e1000, ehci, fbgeneric, hda, i2cdw,
i2chid, igb, iwlwifi (12), nvme, ohci, pcnet, ps2kbd, ps2mouse, rtl8139,
rtl8169, rtw8852be (17), sdhci, uhci, usbhid, usbstorage, uvc, virtioblk,
virtiogpu, virtioinput, virtionet, vmsvga, xhci`. `system/libs` (259 files),
`system/apps/{calc,dalvik,edit,hello,info,ipc,justscript,sandbox,snake,
winrun,...}`. Boot: BIOS stage1/stage2 + UEFI app both construct `#[repr(C)]
BootInfo` (mirrored in `stage2.asm` and `boot/uefi`), choose slot from
`JUSTOS/BOOT.CTL`, load kernel + boot pack (`boot:`) + system volume; drivers
are normal processes loaded from the boot pack; A/B slots with SHA-256.

## Moss

Workspace: root crate (kernel), `libkernel`, `moss-macros`, `usertest`,
`Justfile`, `Dockerfile`, `flake.nix`, `scripts/{create-image.sh,qemu_runner.py}`,
`etc/syscalls_linux_aarch64.md`. Kernel `src/`: `arch/` (36 files), `clock/`,
`console/`, `drivers/` (41), `fs/` (43), `interrupts/`, `kernel/` (9),
`memory/` (10), `net/` (13), `process/` (39), `sched/`, `sync/`, `testing/`.
`libkernel/src/{arch,error,fs,memory,proc,sync}` with feature gates `sync`,
`alloc`, `paging`, `address_space`, `proc`, `fs`, `proc_vm`, `kbuf`, `all`;
`CpuOps` trait abstracts coreId/interrupt-mask/halt and all sync/memory
primitives are generic over it; strongly typed `VA`/`PA`/`UA`; host tests
validate arch logic on x86; `usertest` runs guest syscall tests.

## StarryOS, SaeOS, DragonOS, vibeOS (condensed)

- **StarryOS**: `kernel/src/{config,file,mm,pseudofs,syscall,task}` (syscall
  split into ~47 files), root `src/main.rs` + init script, `make/` platform/
  cargo/feature/qemu mk files, `scripts/{ci-test.py,test.sh}`; subsystem
  crates from org `starry-process`, `starry-signal`, `starry-vm`.
- **SaeOS**: `kernel/src/{arch/x86_64 (39), boot, boot_test/{dma_msi,iommu,pci,
  smp,smp_stress,user}, collections/{map,set,hasher}, crypto/{mod,policy,
  socket}, drivers/{virtio*,pci,fb,font,hda,ac97,seat,vt,tty,xhci,vfio,vga,
  virtio_gpu,keyboard,mouse,serial,console}, exec/{elf,stack}, fs/{cache,dcache,
  credentials,devfs,event_fds,...}}`; `shared/{crypto,elf,vdso-abi}` (host-
  testable shared crates); `tools/{c-api-core,c-api-macros,mkheaders,
  host-tests,kani-buddy,kani-mapping,kani-ring,mkinitramfs,ratconf}`;
  `userspace/{init,getty,login,sh,coreutils,ldso,libcrypto,libopenssl,
  libsaeos,sshd,hello}`; `configs/*.toml`; display API doc separates adapters/
  permissions, Rust API, raw ioctl ABI records, async presentation, VTs,
  local client buffers.
- **DragonOS**: `kernel/src/{arch/{x86_64 (128),riscv64 (51),loongarch64 (37)},
  bpf/{classic,helper,map,prog,sys_bpf,verify...}, cgroup/{controllers,cpu,
  cpuset,freezer,memory,pids_account,threaded,file_permissions}, debug/{kprobe,
  klog,jump_label,rcu,task_dump,tracing,traceback,...}, driver/{acpi,base,
  block,char,clocksource,disk,firmware,input,...}, fs, mm, net, process,
  sched, syscall, ipc, time, ...}`; `kernel/crates/` ~24 helper crates
  (`another_ext4`, `smoltcp`, `rust-slabmalloc`, `kprobe`, `kdepends`,
  `kcmdline_macros`, `asm_macros`, `rbtree`, `ida`, `napi-state`, `net-gso`,
  `pvm-bootstrap`, ...); `build-scripts/{kernel_build,gen_kallsyms}`;
  `config/{app-blocklist.toml,rootfs-manifests}`.
- **vibeOS**: `boot/efi`, `kernel/src/{arch/aarch64, console, drivers/{pci (6),
  virtio (12), block,display,entropy,fw_cfg,gfxdemo,input,lfb,net,observer,
  partition,rtc}, dtb, fs/{console,disk,fairlock,initrd,ops,secrets,writeback,
  tests}, irq, mm/{addr,asid,buddy,frame,heap,kpage,kstack,layout,mmio,vm},
  net/{socket,watch,tests}, object/{channel,display,futex,handle,input_queue,
  service,signal,timer,vmo,tests}, proc/elf,...}`; `libs/` 22 crates (`abi,
  agent, app, archive, crypto (132), fdt, flate, fs, gfx, html, http, json, net,
  proto, rt, ssh, term, text, tls (302), ui, wm (26)`); `user/` apps;
  `xtask/`; tests alongside modules and e2e harness.

## FreeTNU, OchraOS, KontsnorOS, others

- **FreeTNU**: `kernel/src/{arch,drivers,fs,mm,net,proc,syscall}` (~94 files),
  `userland/`, `tools/{build_rootfs.py,ci/,ed25519.py,fetch_universe.py}`,
  `rootfs/{etc,home,root,usr,var}`, `boot/limine.conf`, `ROADMAP.md`.
- **OchraOS**: `frame/src/{arch,mm}` (GPL-2.0-only unsafe TCB crate),
  `kernel/src/{block/{buffer,cache,crc32,file,gpt}, fs/{ext4,procfs,root,
  synthetic,sysfs,tmpfs}, selftest/{ext4,locks,root,storage}, syscall/{credentials,
  files,memory,mounts,names,paths,poll,process,signal,system}, tty/{pty,serial,
  termios}, vfs/{file,inode,page_cache,path,permission}}`, `fs/ext4/fuzz`,
  `journal/`, `userspace/`, `xtask/`, `LICENSES/` (per-file SPDX), docs
  `architecture/decisions/ext4/memory/security/storage/vfs/roadmap`.
