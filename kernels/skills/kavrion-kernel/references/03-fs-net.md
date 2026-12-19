# 03 — Filesystems, VFS and networking

Sources: `kernel-meta/docs/08-vfs-filesystems.md`, `09-red-y-ipc.md`,
`kernel-fs/README.md`, `kernel-fs/docs/{tecnica,estructura}.md`,
`kernel-net/README.md`, `kernel-net/docs/*`, `libs/ext4-ro`, `HANDOFF.md`.

## Filesystems and VFS

`repos/kernel-fs/src/`:

| Module | Responsibility / notes |
|---|---|
| `vfs/` | VFS core shared by filesystems; tests in `vfs/tests` |
| `ext4_fs/` | ext4 RW without journal (ADR-0019); extent support, `dir_cache.rs` (LRU 16384 entries, invalidated on create/mkdir/unlink/rmdir/symlink/hard_link/rename, `DirLookup::Hit/Absent`), `inode_cache.rs` with `Weak<InodeSlot>`, `MountContext` in `inode.rs`; read-ahead 8 blocks/32 KiB; block cache 2 MiB |
| `tmpfs/` | tmpfs with metadata mutation, `MAP_SHARED|PROT_WRITE` `shared_writable` path with pins, PTE SHARED, writeback on munmap/exit/msync |
| `devfs/` | devtmpfs: `/dev` nodes, block/char, symlinks (`SymlinkInode`, follow/nofollow, readlink, unlink), mutable metadata (`set_mode`/`set_owner`), console/tty nodes, `/dev/tty0` alias; split into `devfs/{mod,nodes,block,links}` |
| `devpts/` | `/dev/pts` PTY nodes |
| `procfs/` | dynamic `/proc` (self, fdinfo, maps, mountinfo, ns, sys/kernel, uptime, version, etc.) |
| `sysfs/` | `/sys` device/class/bus tree, `/sys/dev/{char,block}`, `/sys/class/*` symlinks, `uevent`, `/sys/fs`, cgroup2 hooks |
| `cgroup2/` | cgroup2 filesystem: files, `cgroup.events` (synthetic `IN_MODIFY` on procs/threads/freeze changes, `DELETE_SELF`/`IGNORED` on rmdir), CPU accounting status per HANDOFF; tests in `cgroup2/tests` |
| `mount/` | mount table and dispatch (global/flat in current implementation; per-process mount namespace work per HANDOFF) |
| `overlay/` | overlay filesystem support (persistent overlay path for live/persist) |
| `ninep/` | 9p RO/RW client (virtio transport) |

`libs/ext4-ro`: independent `no_std` ext4 read library with host tests,
`readdir_inode(ino)` API; incubator for complex reusable code; keep it free of
kernel/hardware dependencies.

Key behaviors and invariants:

- **Ext4 is the MVP root**: RW, no journal (consistency caveats are known).
  btrfs and LUKS are explicitly out of MVP. Do not promise them.
- **Performance**: directory-entry cache + weak inode cache cut boot time from
  ~41 s to ~28 s and `scandir+stat /usr/bin` from 1365.6 ms to 186.7 ms. Keep
  invalidation complete on every mutating op; `dir_cache` misses must not leak
  stale entries.
- **Page cache** (`kernel/src/page_cache/{global,tests}.rs`): global LRU with
  `BTreeSet<(last_used, Key)>` (previous O(n) eviction removed),
  `DEFAULT_CAPACITY=4096` pages = 16 MiB, `LARGE_READ_BYPASS` for reads >=
  128 KiB (read directly from inode), direct reads still use ext4 block cache
  + virtio-blk 32 KiB bulk DMA. Known remaining debt historically: cache
  capacity/eviction tuning, large sequential reads.
- **VFS nodes**: devfs/AF_UNIX VFS node interplay and page recycling caused a
  glibc PID1 heap corruption (`corrupted size vs. prev_size`) fixed by `brk`
  shrink freeing frames; see `02-abi-and-syscalls.md`.
- **Symlinks**: `/dev/log`, `/dev/fd`-style nodes, `/proc/<pid>/ns/*` magic
  symlinks resolved in path walk/access; preserve `O_NOFOLLOW` semantics.
- **Pseudo-fs**: proc/sysfs must not be forced RDONLY (systemd writes sysfs
  when allowed); `uevent` writable; proc/sysfs `statx` reports
  `STATX_ATTR_MOUNT_ROOT`; `st_dev`/`st_rdev` non-zero.
- **Mounts**: classic mount covers bind/rec/remount/move/overmount/detach;
  new mount API (`fsopen`/`fsconfig`/`fsmount`/`move_mount`) in
  `kernel/src/syscall/mount_api.rs` + `kernel/src/fd/mount.rs`;
  `open_tree`/`fspick`/`mount_setattr` semantics per current code/HANDOFF.
  `mountinfo` publishes mount IDs consistent with `statx`.
- **FS metadata/xattrs**: xattrs syscall area in
  `kernel/src/syscall/xattr`; ext4 journal replay is a design item, not in
  current MVP ext4.
- **FIFO/flock/console**: FIFO `O_RDWR` (`PipeDual`, needed by dm-event),
  flock stable inode key for non-regular files (`/dev/console`, fifos, chardev).

## Networking

`repos/kernel-net/src/`:

| Module | Notes |
|---|---|
| `stack/` | IPv4/ARP/ICMP/UDP/TCP; TCP retransmission/congestion still limited relative to full Linux (check docs); loopback fast; DHCP client validated (`10.0.2.15/24` gw `10.0.2.2` DNS `10.0.2.3` in QEMU user-net) |
| `stack/tcp/` | TCP client/server; server listen/accept validated (F3) |
| `unix/` | AF_UNIX SOCK_STREAM/DGRAM/SEQPACKET, SCM_RIGHTS/SCM_CREDENTIALS/SCM_TIMESTAMP*, `SO_PASSCRED`, `SO_PEERCRED`, `SO_PASSPIDFD`, large SCM_RIGHTS sharing real `FdObject`, sendmmsg, shutdown, poll/epoll wakeups |
| `netlink/` | generic netlink core, `route/`: RTM_GETLINK/GETADDR dumps, ACK/DONE, mutations, groups, options for iproute2/NetworkManager; `NETLINK_KOBJECT_UEVENT` groups 1/2, unicast/multicast, snapshot at bind (IFINDEX included), replay inventory with `/dev/char`+`/dev/block`; `NETLINK_GENERIC` |
| glue in `repos/kernel/src/net/` and `syscall/net/` | fd_poll on sockets/netlink/console, `ioctl(SIOCOUTQ)`, AF_UNIX VFS nodes |

Validation state (from HANDOFF 2026-12-17):

- NetworkManager starts without crash and manages `lo` and `eth0` as
  `connected` (`externally`); `ip a`/`ip route`, HTTP/TCP to `10.0.2.2` work;
  udev identifies interfaces via sysfs/uevent.
- `/etc/resolv.conf` is copied from initramfs to root by the official init;
  external DNS could not be verified because the host did not resolve.
- **ICMP sockets** `SOCK_DGRAM/SOCK_RAW` are missing: `ping` fails. This is a
  known limitation, a good small task if requested.
- `NETLINK_ROUTE` scope is minimal-but-working for NetworkManager/iproute2; no
  netfilter/eBPF by design (ADR-0011).
- AF_UNIX `SOCK_SEQPACKET` and sockaddr without trailing NUL were required by
  dbus-broker/systemd-coredump; do not regress.

## Practical debugging

- Kernel logs: serial log in QEMU (`cache/f6/logs/*.log`, `cache/live-test/*.log`);
  search `kernel: enosys`, unit failures, oops/panic markers.
- In-guest checks: `ip a`, `ip route`, `resolvectl`/`NetworkManager` status,
  `systemctl --failed`, `journalctl -b`, `busctl`, `strace` if present.
- Host tests: `cargo test -p kernel-fs --offline`,
  `cargo test -p kernel-net --offline`, `cargo test -p ext4-ro --offline`
  (lib names per Cargo metadata), plus full workspace test.
- Smokes touching fs/net: `filemap-smoke.py`, `pty-smoke.py`,
  `ptyjob-smoke.py`, `dhcp-smoke.py`, `tcp-server-smoke.py`,
  `xpm-net-smoke.py`, `f6-rootfs-smoke.py` (see
  `references/06-testing-validation.md`).
- QEMU user network defaults used in lab: guest `10.0.2.15/24`, gateway
  `10.0.2.2`, DNS `10.0.2.3`.
- When adding a syscall/ioctl in a filesystem or socket, add a host unit test
  for pure logic and a guest smoke or fixture for syscall semantics; update
  the repo's `docs/tecnica.md` and `docs/estructura.md`.
