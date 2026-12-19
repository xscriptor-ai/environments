# vibeOS dossier

Snapshot: 2026-12-18. Repo: https://github.com/DimitriFourny/vibeOS · License:
MIT · Stars: 1,062 · Active (pushed 2026-12-04) · Architecture: AArch64 (QEMU
`virt` only) · Created 2026-11-30 to 2026-12-03 by LLM agents
(Claude Opus 5.5 agents, coordinated by Claude Fable 5.2; no hand-written
code; human direction only).

## What it is

From-scratch arm64 monolithic OS in Rust with a graphical desktop; zero
third-party crates (only Rust `core`, `alloc`, host `std` for build tool);
~259,000 lines Rust (kernel 34k, libraries 141k, programs 68k, build tool
14k); kernel image 739 KiB; whole system image 42 programs/fonts/CA roots =
10.8 MiB; kernel entry to first desktop frame 10 ms; idle desktop RAM 11 MiB
(30 MiB with terminal, monitor, calculator). Tickless scheduler, `wfi` idle,
damage-rectangle compositor redraws.

## Architecture

- **Kernel**: small monolithic kernel with a **handle-based object model** —
  processes, threads, memory objects, channels, files, sockets; **rights on
  every handle**. This is the model Kavrion's architecture doc cites
  (handles/capabilities inspired by vibeOS/Asterinas).
- Preemptive **SMP scheduler** with per-CPU run queues, fair-share virtual
  runtime, work stealing.
- Virtual memory with W^X everywhere, buddy allocator, slab heap with per-CPU
  caches.
- Hardware via device tree: PL011, GICv2/v3, ARM generic timer, PSCI, PL031,
  virtio (gpu, input, blk, net, rng) over MMIO or PCI with MSI-X.
- Boot: QEMU `-kernel`, or UEFI with own loader on GPT disk image.
- Storage/network: persistent copy-on-write filesystem tested with power cuts
  at random moments; IPv4 stack (Ethernet, ARP, ICMP, UDP, TCP, DHCP,
  loopback), DNS in userspace.
- Crypto from scratch, constant-time where it matters (SHA-2, HMAC, HKDF,
  ChaCha20-Poly1305, AES-GCM, X25519, Ed25519, ECDSA, RSA verify; Wycheproof/
  NIST CAVP/RFC vectors), TLS 1.3 client with X.509 path validation, SSH-2
  server (stock OpenSSH client can `ssh` into guest).

## Desktop (own protocol/compositor, not Wayland)

- Userspace compositor with **shared-memory surfaces and damage tracking**;
  windows move/resize/tile/maximize/minimize; light/dark themes; UI scaling
  100–200%.
- 2D graphics library with TrueType rasterizer; widget toolkit on top.
- Apps: Terminal, Files, Editor, Calculator, System Monitor, Settings, About,
  widget gallery.
- Shell/tools: bash-like shell (if/while/for/case, functions, `$()`, `$(( ))`,
  `[[ ]]`, heredocs, pipelines, redirections with separate error stream,
  `set -euo pipefail`); grep/sed/sort/uniq/cut/tr/head/tail/wc/find/diff/
  patch/tar/gzip/unzip/curl/wget/nc/ping/host/ifconfig; linear-time regex;
  `web` reads pages as plain text (no browser).
- In-OS agent `/bin/agent` talks to a model over HTTPS (Anthropic/DeepSeek),
  reads/edits files, runs shell commands, fetches pages, asks before actions;
  API key in a protected secret store unreachable by path-taking syscalls.

## Build, tests, methodology

- `cargo xtask run [--headless] [--release] [--smp N] [--mem MB] [--res
  WxH] [--scale 150] [--kbd fr] [--uefi] [--bus pci] [--theme dark] [--ssh
  --ssh-key KEY.pub] [--tcg]`; `cargo xtask screenshot out.png`.
- Tests: `cargo xtask test` (kernel self-tests + guest userspace suite),
  `cargo xtask e2e` (headless: pixel checks + injected keyboard/mouse),
  `cargo xtask fstest` (persistence across reboots/power cuts), ~1,000 host
  unit tests, ~150 kernel self-tests, ~150 hermetic e2e/integration tests;
  `cargo test -p vibe-gfx` etc. host tests of pure libraries.
- Development model: coordinator writes briefs, starts multiple Opus agents
  in separate git worktrees, runs full matrix in QEMU (HVF/TCG, debug/
  release, 1–8 CPUs, both boot paths/buses), merges; security-sensitive core
  changes (scheduler, memory, crypto, TLS, SSH, secret store) go to a second
  independent agent trying to break them. `CLAUDE.md` is the agent contract
  (hard rules: no third-party crates, stable Rust, no busy-waiting, `unsafe`
  confined/justified).

## Limits (README)

- QEMU `virt` only; no real hardware tried.
- IPv4 only; TLS 1.3 client only; no sound; no web browser; one user and no
  file permissions.
- Cryptography built on audited construction patterns + heavy vector tests
  but not itself audited; don't trust with real secrets.
- Shell bash-like, not bash (no arrays, no word splitting).
- MIT license: attribution-friendly; designs/ideas reusable.

## Lessons for Kavrion

1. **Handle/rights object model** is directly cited by Kavrion's architecture
   doc; vibeOS is a compact, readable implementation of that model.
2. **Zero-dependency, no-busy-wait, confined-unsafe discipline** and
   `CLAUDE.md` agent contract + adversarial second-agent review fit Kavrion's
   local-agent workflow.
3. **Userspace compositor with shm + damage tracking** and e2e pixel/input
   tests are a good model for `kernel-gfx/src/compositor` test coverage; note
   its display protocol is its own (not Wayland), so Kavrion still needs
   standard Wayland clients/compositors.
4. **fs persistence tests with random power cuts** (`fstest`) is a strong
   pattern for Kavrion ext4/Btrfs/snapshot work later.
5. Crypto/TLS/SSH from scratch is impressive but explicitly unaudited; if
   Kavrion ever needs kernel-adjacent crypto, prefer vetted designs and tests
   like vibeOS's vector discipline, with external audit caveats.
6. LLM-agent OS-building methodology (multi-worktree, QEMU matrix,
   adversarial review) matches Ferrix/Rux; compare their `CLAUDE.md`/
   `AGENTS.md` rules.

## Sources

- https://github.com/DimitriFourny/vibeOS (`README.md`, `CLAUDE.md`)
- `docs/screenshots/`

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- `boot/efi`, `kernel/`, `libs/` (22 pure crates: abi, agent, app, archive, crypto, fdt, flate, fs, gfx, html, http, json, net, proto, rt, ssh, term, text, tls, ui, wm), `user/` apps, `xtask/`, `assets/`.
- `kernel/src`: `arch/aarch64`, `console`, `drivers/{pci (6),virtio (12),block,display,entropy,fw_cfg,input,lfb,net,observer,partition,rtc}`, `dtb`, `fs/{disk,fairlock,initrd,ops,secrets,writeback,tests}`, `mm/{addr,asid,buddy,frame,heap,kpage,kstack,layout,mmio,vm}`, `net/{socket,watch,tests}`, `object/{channel,display,futex,handle,input_queue,service,signal,timer,vmo,tests}`, `proc/elf`.
- Patterns: handle/rights object model; zero external crates; host-testable pure libraries under `libs/*`; `xtask` QEMU matrix and `e2e` pixel/input tests; `fstest` power-cut persistence; crypto/TLS/SSH from scratch with test vectors; in-OS agent with protected secret store; `CLAUDE.md` hard rules and adversarial second-agent review.
