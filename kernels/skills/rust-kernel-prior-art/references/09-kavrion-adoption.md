# 09 — Mapping prior art to Kavrion's next work

Snapshot of Kavrion state: HANDOFF 2026-12-17 and `kavrion-kernel` skill.
Use this as a backlog generator, not authority; recheck HANDOFF and discuss
scope with the owner before starting items.

## Where Kavrion already leads or matches peers

- Generic Wayland session smoke green with shims off (`logind`, `seat`,
  `user-manager`, `user-bus`, `weston-headless`, `wayland-info`, `wl-shm`),
  while Asterinas has open Wayland issue #4070 and several peers have no
  Wayland at all.
- Arch-native packaging stack: xpm + `kavrion-kernel-policy` + xinstall +
  KBI/systemd-boot + local repo + consistent branding; Ferrite has Arch-style
  PKGBUILDs but not a full policy/installer; others use NixOS/Debian/Alpine/
  custom userlands.
- Framekernel discipline (unsafe only TCB) matches Asterinas; plus a
  multi-repo dependency graph with explicit limits and 900+ host tests.
- Local evidence culture (smokes, HANDOFF, source-of-truth docs) is on par
  with Ferrix/Rux rigor.
- systemd 262, NetworkManager, dbus-broker, udev, Mesa llvmpipe, TPM2/Secure
  Boot in QEMU, sandbox pieces (namespaces/seccomp/file caps/VFS perms),
  KMA-M3 — broad breadth.

## Gaps / opportunities ranked by leverage (borrow from prior art)

### 1. Real desktop E2E matrix (highest value for "desktop works")

- Extend `wayland-smoke` with a **stock client test** (justOS pattern):
  compile C/Rust client against real libwayland-client + xkbcommon +
  xdg-shell/xdg-decoration, render patterned `wl_shm` window, screenshot
  pixel check, input injection. This is compositor-independent and catches
  DRM/KMS/shm/AF_UNIX regressions.
- Add optional real compositor smokes via xpm lab profile (Sway/wlroots first,
  then Weston, labwc, KDE/GNOME as optional compatibility tests; never
  required/bundled). SaeOS/Ferrite/Sway recipes and Zinnia Weston recipe are
  starting points. Ensure failures become generic ABI fixes, per Kavrion
  policy.
- Validate with `full` profile offline repo (currently only `core` is covered
  offline; ISO/desktop E2E is pending in HANDOFF).

### 2. DRM/KMS completeness for stock compositors

- Audit Kavrion `kernel/src/drm` against what KWin/wlroots/Weston use:
  atomic properties/commits, `GETPROPBLOB`, connector/CRTC state, DRM master/
  drop, `PAGE_FLIP` event delivery, vblank, `DRM_IOCTL_WAIT_VBLANK` if needed,
  GEM close/handle, mmap offset, `SET_CLIENT_CAP`.
- Add DRM sysfs (`/sys/class/drm/card0-*`) and udev tags enough for libinput/
  logind/seat and compositor device discovery.
- dma-buf/PRIME + syncobj (Asterinas PR #4518, Ferrite syncobj timelines) is
  the bridge to hardware buffers/`linux-dmabuf`; mark as post-MVP, don't
  block software Wayland.
- `renderD128` node: decide explicit ENOSYS/ENODEV vs minimal implementation;
  document for Mesa/GBM clients.

### 3. Seat/VT, udev, input breadth

- Verify VT ioctls/console switching (`VT_*`, `KDSKBMODE`, fd ownership),
  seat/logind device ACLs (uaccess), inotify on `/sys`/`/dev`, input sysfs
  attributes (`/sys/class/input/event*`), evdev ioctl set for libinput.
- Use FreeTNU's Plasma Wayland gap table as an audit script; convert each row
  into a smoke assertion.

### 4. ABI conformance and honest ENOSYS register

- Adopt Rux/Ferrite ideas: a compact conformance suite run on host Linux and
  Kavrion guest comparing outputs/errno; an explicit register in HANDOFF/docs
  of intentionally unimplemented syscalls/ioctls/netlink families and their
  observed impact (e.g. ICMP sockets for `ping`, `rseq`, `bpf`/`perf_event`,
  netfilter, open_tree_attr 467).
- Add small missing syscalls that unblock real apps (ICMP `SOCK_DGRAM/RAW`,
  `fadvise64`, `copy_file_range`/`splice` status, `setxattrat` if systemd
  needs it) only with tests and no fake stubs.
- Consider LTP subset in local matrix (Rux shows LTP as forcing function) once
  the lab can run it; keep local-only CI rule.

### 5. Unsafe/TCB hardening borrowed from Rux/Asterinas/rukernel

- Add `#![forbid(unsafe_code)]` to all crates/dirs outside `kernel-core`/arch
  where possible; audited allowlist; repo gate check (Rux model).
- Kani/loom/Miri for sync primitives, page-table/refcount logic where
  host-testable (Kavrion already has host tests for pure logic).
- Typed lock-ordering markers and typed timers in new core code if low-cost;
  at minimum document lock classes and debug assertions for TCB.

### 6. Device model and userland-driver direction

- Asterinas `aster-device` typed bus/class/device/attrs is a clean target for
  `kernel-drivers`/sysfs if the current ad-hoc model becomes a bottleneck.
- Ferrix ring-3 drivers + IOMMU + sealed jobs + restartable drivers is the
  long-term architectural option after MVP hardware/IOMMU; keep KMA modules
  separate (own ABI).
- Ferrite safety practice: blocklist sensitive PCI devices, read-only block
  devices by default during bring-up; adopt for real-hardware tests.

### 7. Boot, distro, self-host, ISO

- Ferrix/Asterinas/Ferrite self-host tests (`rustc`/`cargo` building kernel in
  guest) are the strongest ABI integration test; plan after full profile/ISO.
- A/B boot slots with fallback (Ferrix/OchraOS) could inform xinstall/X Linux
  generation/rollback work outside kernel.
- PVH boot path (Asterinas/Ferrite) is a cheap future alternative to UEFI for
  QEMU/Firecracker; `kernel-boot` abstraction should allow it.
- ISO build validation (`mkarchiso`, interactive + autoinstall, full profile)
  remains the main product gap; compare Ferrix live ISO/installer flow and
  justOS A/B installer UX.

### 8. Testing/observability improvements

- Boot-per-claim evidence + negative controls (Ferrix certification style)
  for critical smokes.
- Tracefs/kallsyms/sysrq/wchan/panic-callchain (Rux) later; cheap first step:
  ensure unambiguous panic/fault logs and `/proc` task stacks.
- Performance gates per subsystem (Rux) and zero-panic soak tests for desktop
  sessions (e.g. long wayland compositor smoke on 4 CPUs).

### 9. Workflow for agents (from Rux/Ferrix/Asterinas)

- Merge-gate checklist command bundle (already `DoD` + smokes) with
  per-subsystem guard bands; negative controls for security checks.
- Code review guideline citations/personas (Asterinas `aster-code-review`).
- Explicit divergence/decision register with evidence (Rux) — Kavrion has ADRs
  + HANDOFF; keep numbers/evidence attached to claims.

## Things to avoid (lessons from prior art)

- Do not switch away from Rust because of Zinnia's C rewrite; address
  build-std/target/alloc/stack pitfalls inside Kavrion's constraints.
- Do not add LinuxKPI, DKMS, or in-kernel NVIDIA/GPU drivers for MVP
  (Asterinas/Ferrite show massive scope; Ferrite keeps NVIDIA in a separate
  feature stack).
- Do not couple kernel or base image to Hyprland/equisdots (owner policy).
- Do not copy GPL-2.0-only/AGPL/unlicensed code without legal review; MPL-2.0
  is file-level copyleft; MIT/BSD/Apache are attribution-friendly.
- Do not trust README claims (especially AI-built projects) without checking
  tests/releases/logs; several have 0–20 stars but are useful references;
  verify before citing externally.
- Do not remove `sysname=Linux` or fake version numbers to silence systemd
  taint; the `old-kernel` taint is benign and identity is owner-approved.
