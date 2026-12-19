# 07 — Development standards and Definition of Done

Full norm: `kernel-meta/docs/19-estandares-desarrollo.md`. Hard summary below;
read the full doc when designing a significant change.

## Security checklist per block (must be addressed in every delivery)

1. **User/kernel boundary**: `copy_from_user`/`copy_to_user`, EFAULT on bad
   pointers, user page fault recoverable (no halt/panic), length/overflow
   validation, no kernel pointers leaked to user.
2. **Memory**: W^X everywhere, guard pages for kernel stacks, heap free of
   leaks/double free, COW/refcount/pin correctness, no stale TLBs, page-cache
   consistency; higher-half/KASLR status honest.
3. **Processes/signals/privileges**: capabilities, seccomp, file
   capabilities, VFS permission enforcement not cosmetic; setuid/setgid
   semantics; ptrace/namespaces honest ENOSYS/EINVAL until implemented;
   signal frame/siginfo/altstack correctness.
4. **DMA/devices/firmware**: IOMMU/VT-d domains per BDF, validate
   descriptors and lengths, no trusting device/firmware data; ACPI table
   validation; strict DMA isolation still a pending item.
5. **ABI surface and verification**: `#[repr(C)]` + `size_of`/`offset_of`
   tests; errno semantics; fuzzing/LTP for parsers and syscalls; differential
   tests vs Linux.
6. **Supply chain**: pinned toolchain, vendored crates only exception `uefi`,
   reproducible builds, SBOM/signing pending for release; no secrets in repo.

Each delivery states: what applies, what was done, what is deferred and to
which phase/goal.

## Modularization rules

- **Soft limit 600 lines/file, hard limit 800.** At/over limit split into a
  domain folder: `mod.rs` + submodules by responsibility (`table.rs`,
  `sched.rs`, `fs.rs`, `mm.rs`, `user.rs`, `tests.rs`, ...). `mod.rs` only
  declares, re-exports, dispatches.
- **Extract to `/home/x/Documents/kernel/libs/<name>/`**: complex,
  layer-independent, reusable code (own crate, `no_std`, host tests, README
  in Spanish, no kernel/hardware dependency). Candidates/history: `ext4-ro`,
  `free-list-alloc`, 9p-codec, acpi-aml, virtio-queue.
- **Do not modularize** if the split adds risk: syscall/IRQ asm, GDT/TSS/IDT,
  context switch, paging core, frame allocator, FPU, UEFI stub. Document the
  exception and extract pure logic to `/libs` instead.
- **`unsafe`**: only TCB (`kernel-core`/`arch`) with `// SAFETY:` and safe
  wrapper APIs; current exceptions in `kernel/src` (loader, user copies,
  init) are debt with `// SAFETY:` and migration note — do not add more.
- No new global state without lifecycle/cleanup plan.
- No `unwrap`/`expect`/`todo!`/`unimplemented!` outside tests; typed errors;
  no `NotSupported` lying when a minimal implementation is required by ABI.
- Comments only where they add value; code must read. English identifiers/
  comments; Spanish docs.

## Per-repo documentation obligation

Every repo has and keeps current: `README.md`, `docs/README.md` (index),
`docs/tecnica.md` (design/API/status), `docs/estructura.md` (file tree,
responsibility per file, where to add code/tests, repo limits). Update them
when moving/creating modules and at phase close. Workspace docs + HANDOFF
must be current when closing a block. No emojis; docs Spanish, code English;
no local absolute paths or internal agent info inside `repos/`.

## Definition of Done (per block/phase)

1. `cargo fmt --check` clean.
2. `cargo test --workspace --offline` green (or affected crate with
   `--manifest-path`, plus explanation if workspace has unrelated failures).
3. `cargo clippy --workspace --all-targets --offline -- -D warnings` clean.
4. UEFI clippy clean (`-p kernel --target x86_64-unknown-uefi --features uefi
   --bin kernel-uefi ...`); `x86_64-unknown-none` check/clippy when TCB/kernel
   touched.
5. Affected smokes run and green (QEMU/KVM or TCG as applicable); F6 release
   image if boot/userspace/systemd touched.
6. Repo docs (`README`, `docs/README`, `docs/tecnica`, `docs/estructura`) and
   workspace/HANDOFF updated as required.
7. Security checklist reviewed and reported; no file-size or `unsafe` rule
   violations; no external crates; dependency limits respected.
8. No commit/push/PR unless explicitly authorized; no remote CI.

## Delivery report format

Return a summary with: files created/modified, main public APIs, tests added,
and result of `cargo check`/`cargo test` (plus clippy/fmt/smokes as relevant).
Do not paste code into the summary. State residual limitations and deferred
work explicitly. Mention any docs updated and any evidence/log paths.
