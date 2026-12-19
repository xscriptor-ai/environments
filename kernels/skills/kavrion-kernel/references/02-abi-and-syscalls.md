# 02 — Linux ABI, syscalls and security surface

Sources: `kernel-meta/docs/07-abi-syscalls.md`, `12-seguridad.md`,
`24-abi-modulos-kavrion.md`, `repos/kernel/docs/tecnica.md`,
`repos/kernel-abi/docs/tecnica.md`, `repos/kernel/docs/estructura.md`.

## ABI contract

- Kernel implements the **Linux x86_64 userspace ABI** (syscalls, ioctls,
  ELF, `/proc`, `/sys`, netlink, D-Bus via systemd) so unmodified Arch/X Linux
  binaries and `xpm`-installed packages run. No Linux internal ABI / KABI.
- Syscall numbers, struct layouts, errno, flags, open flags, ioctl numbers:
  `repos/kernel-abi` + `repos/kernel/src/syscall/numbers.rs`. Use
  `#[repr(C)]`; add `size_of`/`offset_of` tests for every ABI struct.
- Target baseline for userspace: x86_64 Linux; identity reported as
  `Linux 0.1.0-kavrion` (`kernel-abi/src/identity.rs`). See
  `references/01-architecture.md` for the identity constants.
- **ENOSYS policy**: unimplemented syscalls return `-ENOSYS` honestly; never
  `ENOSYS` for something claimed. Triage systemd/udev/NetworkManager/
  `ldconfig`/shadow logs for `kernel: enosys NNN` and decide: implement,
  stub with correct semantics, or leave documented benign. Historical list
  now closed: 164, 221, 248, 303, 321, 326, 334, 437, 463, 81 (fchdir), 251/252
  (ioprio), 25 (mremap), 275 (splice), 467 (open_tree_attr) — check current
  HANDOFF for what remains benign. `ioprio_set` was needed by
  `shadow.service`; `mremap` by Mesa/LLVM; `openat2` accepts known
  `RESOLVE_*` flags; `fsopen` supports sysfs/tmpfs.
- **Pointer/user copies**: all user pointers validated in TCB
  (`kernel-core/src/user_space`, `copy_from_user`/`copy_to_user`), EFAULT on
  bad address, user page fault must not halt the kernel. Never trust
  lengths/offsets from user or network.
- **No unwrap/expect/todo!/unimplemented!** outside tests. Typed errors;
  public APIs return `Result`/`NotSupported`. `unsafe` only in TCB with
  `// SAFETY:`. 600-line soft / 800-line hard file limit; split domains into
  folders with `mod.rs` doing only declarations/re-exports/dispatch.

## Syscall implementation map

`repos/kernel/src/syscall/` is the dispatch/glue layer:
`mod.rs`, `numbers.rs`, `memory.rs`, `process.rs`, `signal.rs`, `socket.rs`,
`system.rs`, `vfs.rs`, and subdirectories `fs/`, `fs_extra/`, `misc_extra/`,
`net/`, `time/`, `xattr/`, `namespace/`.
Core mechanisms live in `repos/kernel/src/process/` (`pending/` completions
and deadlines, `cred/`, `seccomp/`, `file_caps/`, `mm/`, `vma/`, `wait/`,
`uts/`), `repos/kernel/src/fd/` (FD table, char devices, mount fds, ops) and
`repos/kernel/src/vfs/` (namespaces, permissions, tests).

Implementation areas worth knowing (validated features, see HANDOFF history):

- Processes/threads: `clone`/`clone3` with pidfd, `vfork`, `fork`, `execve`
  (static-PIE, `PT_INTERP`, dynamic glibc, auxv, stack), `wait4`/`waitid`
  (`P_PIDFD`), `prctl`, `close_range`, `vfork`, `getrusage`, `ioprio`,
  `futex`, `sched_setaffinity`? (check docs; SMP scheduler was open debt),
  job control, signals incl. `rt_sigqueueinfo`/`rt_tgsigqueueinfo`,
  `alarm`/`setitimer`/`getitimer` (ITIMER_REAL), `rt_sigreturn`/altstack.
- I/O and multiplexing: `poll`/`ppoll`, `epoll` (incl. `epoll_pwait2`,
  `EPOLLET`, `EPOLLONESHOT` status per docs), `eventfd`, `timerfd`,
  `signalfd`, `memfd_create` + sealing, pipes/FIFOs, PTYs (`/dev/pts`,
  UNIX98), `preadv`/`pwritev`, `sendmmsg`/`recvmsg`, `copy_file_range`/
  `splice` status per HANDOFF, `openat2`, `fchmodat2`, `fallocate`,
  OFD locks, `flock`, xattrs.
- Credentials/security: uid/gid/supplementary groups, capabilities
  (`capget` v3 behavior, `capset` only bits in permitted), ambient caps,
  securebits, `PR_GET_DUMPABLE`, `file capabilities`, `seccomp` BPF,
  `unshare`/`setns` for mount + UTS namespaces (others honest
  `EINVAL`/`ENOSYS` until needed), cgroup2 files under `kernel-fs/src/cgroup2`,
  VFS permission checks (`vfs/permissions`). UTS/mnt namespaces visible under
  `/proc/<pid>/ns/{mnt,uts}`.
- Mount API: classic `mount(2)` with bind/rec/bind/remount/move/overmount/detach;
  new API `fsopen`/`fsconfig`/`fsmount`/`move_mount` in
  `syscall/mount_api.rs`, `fd/mount.rs`; `open_tree`/`fspick`/`mount_setattr`
  were intentionally `-ENOSYS` for a systemd probe at one point — check code
  and HANDOFF before assuming. Mount table is global/flat in current code
  (per-process mnt namespace was in progress/landed? verify).
- `/proc` and `/sys`: dynamic procfs/sysfs (`kernel-fs/src/procfs`,
  `sysfs`), `/proc/sys/kernel/{hostname,osrelease,ostype,version,cap_last_cap,
  random/boot_id}`, `/proc/self/{fdinfo,maps,mountinfo}`, `oom_score_adj`,
  `/sys/dev/{char,block}`, `/sys/class/*` symlinks, writable `uevent`,
  `/sys/fs/cgroup2`, `/dev/char|block` synthetic entries, devtmpfs metadata
  mutation, `/dev/log` symlink to `/run/systemd/journal/dev-log`, `/dev/tty0`
  alias (major 4, minor 0) for `getty@tty1`.

## Semantics traps seen in practice

- **Thread/poll completion bug**: poll/epoll/deadline wakeups once used the
  thread slot instead of the thread-group leader; fixed with
  `resource_slot_for` in `process/table.rs` used by
  `process/pending/{complete.rs,deadline.rs}`. Symptom was GLib/
  NetworkManager crash (`iks->is_bored`) and false `POLLNVAL`. Preserve this
  invariant when touching pending completions.
- **AF_UNIX**: `SOCK_SEQPACKET` (systemd-coredump), sockaddr without trailing
  NUL (dbus-broker), `SCM_RIGHTS` shares the real `FdObject` across slots
  (`fd_dup_from`), `SO_PASSCRED`/`SO_PEERCRED`/`SO_PASSPIDFD`, large stream
  sendmsg > 256 KiB, `ioctl(SIOCOUTQ)` must not return ENOTTY on sockets
  (dbus-broker treats it as fatal).
- **epoll edge-triggered**: EPOLLET implemented with armed state and I/O
  activity epoch; an extra wake on unrelated ready fds was a known precision
  issue; EPOLLONESHOT part of debt/closed status — check docs.
- **brk shrink**: must unmap and free fully-unused pages above the new break
  (keeps the partial page); regression test
  `process::tests::brk_shrink_releases_only_fully_unused_pages`.
- **Static-PIE/`ld.so`**: `execve` loads ET_DYN without `PT_INTERP` with bias,
  full auxv and high stack (needed by `ldconfig`).
- **Console**: canonical discipline (ICANON/ECHO/ECHOE/ECHOK/ICRNL, erase/
  kill), `getrusage`, `vhangup`, `/dev/tty0` alias, `Pending::ConsoleRead`;
  `getty@tty1` and `serial-getty@ttyS0` both used for validation.
- **openat2**: accept known `RESOLVE_*`; `fsopen` must handle `sysfs` as well
  as tmpfs (systemd).
- **uname/version**: systemd taint `old-kernel` is expected with 0.1.0; do
  not break `sysname=Linux` or glibc/systemd compatibility to remove it.
- **Netlink ACK**: ACK uses `nlmsg_pid` of sending port; padding/alignment
  tolerance needed for iproute2 messages; sysfs `uevent` includes `IFINDEX`.

## Testing ABI work

- Host unit tests live beside modules (`#[cfg(test)]` / `tests.rs`) and run on
  x86_64 host; differential checks against Linux are the gold standard (run
  the same small static/dynamic binary on host Linux and in Kavrion guest;
  compare stdout/errno/fields). Follow the pattern used in `kernel-tests`
  fixtures and smokes.
- Add a minimal reproducer binary/fixture for each bug (systemd unit log,
  strace line, raw syscall).
- Run: `cargo test -p kernel --offline`, affected crate(s), full workspace
  test and clippy (host + UEFI) before closing a block. See
  `references/06-testing-validation.md`.
- Update `repos/<repo>/docs/{tecnica,estructura}.md` when adding modules or
  syscall areas; record residual benign ENOSYS in HANDOFF with evidence.
