# proot limitations and workarounds

## No real root

proot fakes UID 0 by intercepting `getuid`, `setuid` and related calls. Real
privileged operations fail:

- `mount` and `umount` (except proot's own bind mounts)
- `mknod`
- changing kernel parameters
- `iptables`/`nftables` changes to the host
- loading modules
- raw device access

Workarounds:

- Do privileged work in Termux's userspace or on a PC.
- Use bind mounts supplied by proot-distro (`--bind`) instead of mounting inside.
- Use userspace networking and proxies instead of firewall rules.

## No namespaces or isolation

containers share the Android process, network and filesystem view with Termux
except where proot rewrites paths. A container:

- Can access Termux `$HOME` if bound or via `/proc` paths where permitted.
- Can see host network sockets.
- Is not a security boundary.

Do not run untrusted code in a proot container and assume it is contained.

## No systemd

systemd requires PID 1, cgroups and writable system paths. proot cannot provide
these. Symptoms: `systemctl` hangs or fails, services do not start, `Failed to
connect to bus`.

Options:

- Run the service directly in the foreground.
- Use OpenRC in Alpine.
- Use s6, runit or a small supervisor.
- Start daemons from a login script.

## Syscall gaps

Some applications call syscalls proot does not fully emulate:

- `openat2` (newer kernels) may fail.
- `clone3` may fail; some runtimes fall back to `clone`.
- `io_uring` is unsupported.
- Certain `statx`, `futex` and namespace calls behave differently.

Symptoms: `Function not implemented`, crashes in newer runtimes, container tools
failing.

Workarounds:

- Use older or statically linked runtimes.
- Disable `io_uring`.
- Set runtime flags to avoid `clone3`/`openat2` where possible.
- Prefer distributions and packages known to work under proot.

## Networking

There is no network namespace, so:

- Services bind to the shared host network.
- Port conflicts with Termux processes are possible.
- `--redirect-ports` helps with forwarding but is not isolation.
- DNS configuration is injected; custom resolvers may need manual setup.

Also:

- `ping` may fail without raw socket capability; use TCP checks.
- `traceroute` and packet capture need root and usually do not work.
- IPv6 support depends on the Android network.

## Performance

`ptrace` intercepts syscalls. Costs:

- Higher CPU on `fork`/`exec` heavy workloads.
- Slower file metadata operations.
- Build times longer than native.
- Some workloads are close to native; others are noticeably slower.

Mitigations:

- Reduce syscall-heavy operations.
- Use prebuilt packages and wheels.
- Keep the rootfs on fast app-private storage.
- Avoid nested proot.

## Nested proot and containers

Running proot inside proot, or Docker/Podman inside proot, is unsupported. It may
appear to start and then fail unpredictably. Do not rely on it.

## Android process lifecycle

The container is only as durable as the Termux app process. Android can kill it:

- Under memory pressure.
- When the phantom process limit is hit.
- When the app is not battery-exempt.

Mitigations: `termux-wake-lock`, disable battery optimisation, address the
phantom process killer on Android 12-13, and use Android 14's child-process
toggle.

## Graphics

proot does not provide a display. Use Termux:X11 with `--shared-tmp --shared-x11`.
GPU acceleration depends on virgl/Zink and the host driver, not on proot.

## Audio

No audio device inside the container by default. Use PulseAudio with
`PULSE_SERVER` pointing at the host server.

## Architecture

Cross-architecture containers need an emulator (`--architecture`, `--emulator`).
Emulation is much slower and not all images are available. Prefer a native
architecture image.

## Compatibility summary

| Feature | proot-distro |
|---|---|
| Real root | No (fake) |
| Namespaces | No |
| systemd | No |
| Kernel modules | No |
| cgroups | No |
| Network isolation | No |
| Bind mounts | Yes (host-driven) |
| Multiple distros | Yes |
| GPU via virgl/Zink | Yes (with Termux:X11) |
| Audio via PulseAudio | Yes (with host server) |
| Nested containers | No |
| Security isolation | No |
