# Building and packaging

## Build environment options

| Method | When to use | Notes |
|---|---|---|
| Docker (`ghcr.io/termux/package-builder`) | Default, reproducible | Runs the same image as Termux CI. Recommended. |
| Host Ubuntu/Arch | Local iteration without Docker | Requires Android SDK/NDK setup. |
| VirtualBox/Vagrant | Windows or isolated VM | Provided Vagrantfile. |
| On-device | Small packages, no PC | Slow; subset only; `TERMUX_NO_CLEAN=true`. |

## Docker workflow

```sh
git clone https://github.com/termux/termux-packages
cd termux-packages
./scripts/run-docker.sh
# inside the container, repository mounted at /home/builder/termux-packages
./build-package.sh -I <package>
```

Rebuild the container image when the NDK path changes:

```sh
./scripts/update-docker.sh
```

Each checkout needs its own container because the repository directory is a
volume mount. Use `CONTAINER_NAME` to create separate containers.

## Build flags

| Flag | Effect |
|---|---|
| `-a <arch>` | Target architecture; default `aarch64`. |
| `-I` | Install dependencies from the repository instead of building them. |
| `-f` | Force rebuilding the package. |
| `-F` | Force rebuilding the package and its dependencies. |
| `-r` | Re-download source archives. |
| `-c` | Continue from the make step after a failure. |
| `-d` | Debug build. |
| `-D` | Build from `disabled-packages`. |
| `-o` | Open a shell in the build environment for the package. |

Typical iteration:

```sh
./build-package.sh -f -I <package>
```

## Package directory

A package lives under `packages/<name>/` and normally contains:

- `build.sh`: metadata and build steps.
- Patches applied to the upstream source.
- Optional `*.subpackage.sh` files.

Key variables in `build.sh`:

- `TERMUX_PKG_HOMEPAGE`
- `TERMUX_PKG_DESCRIPTION`
- `TERMUX_PKG_LICENSE`
- `TERMUX_PKG_MAINTAINER`
- `TERMUX_PKG_VERSION`
- `TERMUX_PKG_SRCURL` and `TERMUX_PKG_SHA256`
- `TERMUX_PKG_DEPENDS`
- `TERMUX_PKG_BUILD_IN_SRC`
- `TERMUX_PKG_EXTRA_CONFIGURE_ARGS`
- `TERMUX_PKG_HOSTBUILD`
- `TERMUX_PKG_ON_DEVICE_BUILD_NOT_SUPPORTED`

## Porting rules

1. Patch hardcoded FHS paths (`/bin`, `/usr/bin`, `/etc`, `/var`) to the Termux
   prefix or use the build system's path substitution.
2. Do not depend on glibc-only symbols; bionic lacks many GNU extensions.
3. Do not use `forkpty` assumptions that require `/dev/ptmx` permissions the
   app does not have.
4. Do not install outside `$PREFIX`.
5. Run `termux-elf-cleaner` on produced binaries (normally automatic).
6. Respect Android's lack of `setuid`; do not ship setuid binaries.
7. Prefer patches upstreamable to the project.

## Build phases

The build system runs roughly:

1. Download and verify sources.
2. Extract and apply patches.
3. Configure with the NDK toolchain.
4. Build.
5. Install into a staging prefix.
6. Strip, clean ELF, and package.
7. Emit `.deb` files into `output/`.

The helper functions (`termux_step_*`) can be overridden in `build.sh` for
non-standard projects.

## On-device build setup

```sh
pkg install -y build-essential git
git clone https://github.com/termux/termux-packages
cd termux-packages
./scripts/setup-termux.sh
TERMUX_NO_CLEAN=true ./build-package.sh -I <package>
```

Constraints:

- The host `termux-exec` must work; otherwise the build fails.
- Some host tools are unavailable and the corresponding packages are marked
  unsupported for on-device builds.
- Storage and CPU are the bottleneck; expect long builds and heat.
- Use a wake lock for multi-hour builds.

## Lightweight packaging

For scripts and a few files, `termux-create-package` is enough:

1. Create a staging tree with `usr/bin`, `usr/share`, and so on.
2. Write `manifest.json` with name, version, arch, description, maintainer,
   dependencies and files.
3. Run `termux-create-package manifest.json`.
4. Inspect with `dpkg-deb -I` and `dpkg-deb -c`.
5. Install with `pkg install ./<file>.deb` or `dpkg -i`.

This does not patch binaries or resolve cross-compilation; it is for simple
assets and scripts.

## CI and distribution

Upstream builds on GitHub Actions and publishes to `packages.termux.dev`. TUR
builds its own components and publishes through GitHub Pages and Releases. For a
private repository, `termux-apt-repo` can generate an APT repository from a set
of `.deb` files.

## Verification

```sh
dpkg-deb -I out/*.deb
dpkg-deb -c out/*.deb
ldd $PREFIX/bin/<binary>
readelf -d $PREFIX/bin/<binary> | grep NEEDED
```

Ensure no dependency points into `/system/lib` or a build-host path. A binary
that only works on the build host is not a valid Termux package.
