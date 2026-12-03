---
name: termux-packages
description: Use when installing, updating, troubleshooting or building packages in Termux: pkg and apt commands, main/x11/root/tur repositories, mirrors and termux-change-repo, science and games merge, TUR components and PyPI index, termux-create-package, and the termux-packages build system (Docker, on-device, cross-compilation). Also use when a repository or dependency error blocks installs.
---

# Skill: termux-packages

Package management and package building for Termux. The package format is Debian
`.deb`; `pkg` is a wrapper over `apt` tuned for Termux.

Baseline: rolling `main`, `x11`, `root` and community `tur` repositories.
Termux app stable 0.118.3.

## Package manager basics

```sh
pkg update
pkg upgrade
pkg install <name>
pkg uninstall <name>
pkg reinstall <name>
pkg search <regex>
pkg show <name>
pkg list-installed
pkg list-all
pkg files <name>
pkg clean
pkg autoremove
```

`pkg` accepts `apt`-style flags and passes them through. `apt` also works:

```sh
apt update
apt install <name>
apt remove <name>
apt search <name>
apt show <name>
dpkg -L <name>
```

Rules:

- Run `pkg update` before installing after a long pause.
- Never run `apt` or `pkg` under `su`; Termux package managers are patched to
  refuse root and root-owned files break the prefix.
- Do not mix Termux packages with hand-copied glibc binaries in `$PREFIX`;
  Android uses bionic and the linker will fail.
- Prefer `pkg install` over downloading `.deb` files from random sites.

## Repositories

| Repository | Contents | Enable |
|---|---|---|
| `main` | Almost all CLI, language, library and server packages | Default |
| `x11` | X11 stack, desktops, GUI apps, Termux:X11 package | `pkg install x11-repo` |
| `root` | Packages that require a rooted device | `pkg install root-repo` |
| `tur` | Community packages, prebuilt wheels and niche tools | `pkg install tur-repo` |

The old `science` and `games` repositories were merged into `main`. If they are
still configured, remove their repo packages:

```sh
apt remove science-repo game-repo
```

Do not enable `root-repo` on an unrooted device. Its packages assume real root
and will fail or destabilise the install.

`tur-repo` is not an official Termux repository. Report TUR package issues to the
TUR project, not to Termux maintainers.

## Mirrors and repository errors

The default is `https://packages.termux.dev`. Mirrors are listed in the Termux
wiki. Symptoms of a stale or blocked mirror:

```
E: The repository '... Release' does no longer have a Release file.
N: Metadata integrity can't be verified, repository is disabled now.
```

Fix:

```sh
termux-change-repo
pkg update
pkg upgrade
```

`termux-change-repo` updates the selected mirror for each enabled repository. It
does not fix a wrong device clock, a broken DNS resolver or no connectivity.
Check `termux-info`, `date`, `ping` and a browser fetch before blaming the
mirror.

Sources live in `$PREFIX/etc/apt/sources.list` and
`$PREFIX/etc/apt/sources.list.d/`. Editing them by hand is possible but
`termux-change-repo` is safer.

## Dependencies and conflicts

- Termux packages encode dependencies in `.deb` metadata; `apt` resolves them.
- Python, Node, Ruby and Rust package managers often want to build native
  extensions. Install the matching Termux build toolchain rather than assuming
  a prebuilt wheel exists.
- Wheels built for manylinux/glibc do not load on Android bionic. TUR publishes
  a Termux-compatible PyPI index:
  `https://termux-user-repository.github.io/pypi/`.
- Mixing a package from TUR with a newer official package can create soname
  conflicts. If a TUR package breaks after `pkg upgrade`, rebuild or remove it
  before upgrading the rest.
- `pkg autoremove` removes orphaned dependencies; review the list before
  confirming.

## TUR (Termux User Repository)

```sh
pkg install tur-repo
pkg update
pkg install <name>
```

Components published by TUR include `tur`, `tur-on-device`, `tur-continuous`,
`tur-hacking`, `tur-electron` and work-in-progress `tur-multilib`. TUR also
hosts prebuilt Python wheels through its PyPI index.

TUR is useful for:

- Packages not accepted into the official repositories.
- Prebuilt Python/Node/Ruby extensions that are painful to compile on-device.
- Older package versions kept for compatibility.
- Electron and browser-adjacent tooling.

TUR packages are community-maintained. Pin versions for reproducible setups and
read the package build script when trust matters.

## Creating a local `.deb`

`termux-create-package` builds a package from a directory tree and a metadata
file without the full cross-compilation environment:

```sh
pkg install termux-create-package
mkdir -p pkgroot/usr/bin
cp myscript pkgroot/usr/bin/
cat > manifest.json <<'EOF'
{
  "name": "myscript",
  "version": "1.0.0",
  "arch": "all",
  "description": "Example script",
  "homepage": "https://example.invalid",
  "maintainer": "@me",
  "dependencies": ["bash"]
}
EOF
termux-create-package manifest.json
```

The package tree must be rooted at `$PREFIX` semantics (for example
`usr/bin/...`); do not use absolute FHS paths. Review the generated `.deb` with
`dpkg-deb -I` and `dpkg-deb -c` before installing.

## Building Termux packages

Official packages are built with `build-package.sh` from `termux-packages`.

Recommended environment: Docker with `ghcr.io/termux/package-builder`.

```sh
git clone https://github.com/termux/termux-packages
cd termux-packages
./scripts/run-docker.sh
./build-package.sh -I bash
```

Common flags:

| Flag | Meaning |
|---|---|
| `-a <arch>` | Build for `aarch64`, `arm`, `i686` or `x86_64`. Default `aarch64`. |
| `-I` | Download dependencies instead of building them. |
| `-f` | Force rebuild. |
| `-F` | Force rebuild including dependencies. |
| `-r` | Re-download sources. |
| `-c` | Continue a failed build from the make step. |
| `-d` | Debug build, no optimisation. |
| `-D` | Build a package from `disabled-packages/`. |

Output `.deb` files go to `output/`.

Build rules:

- Packages must install only under `$PREFIX`.
- Hardcoded `/bin`, `/usr/bin`, `/etc` and `/var` paths must be patched to the
  proper Termux paths.
- Bionic libc differs from glibc; porting may require patches.
- Do not link against Android system libraries by absolute `/system/lib` paths.
- `termux-elf-cleaner` removes unsupported ELF sections after linking.
- Set `TERMUX_PKG_ON_DEVICE_BUILD_NOT_SUPPORTED` when a package cannot build on
  the device.

## On-device builds

The build system can run inside Termux for a subset of packages:

```sh
pkg install -y build-essential git
git clone https://github.com/termux/termux-packages
cd termux-packages
./scripts/setup-termux.sh
TERMUX_NO_CLEAN=true ./build-package.sh -I <name>
```

Notes:

- `TERMUX_NO_CLEAN=true` is required on Android.
- Builds are slow and storage-heavy.
- Not all packages are supported; check the build script for the
  `TERMUX_PKG_ON_DEVICE_BUILD_NOT_SUPPORTED` flag.
- On-device builds of large dependency trees are usually a bad trade; use Docker
  on a PC or TUR prebuilts instead.

## Troubleshooting quick table

| Symptom | Likely cause | Action |
|---|---|---|
| `Release file` missing | Mirror down or rotated | `termux-change-repo`, `pkg update` |
| `Unable to locate package` | Repo not enabled or stale metadata | Check `x11-repo`/`tur-repo`, `pkg update` |
| `Signature verification failed` | Clock, corrupted metadata or mixed source | Fix clock, `pkg clean`, `pkg update` |
| `No space left on device` | Package cache or low storage | `pkg clean`, free space, install in smaller batches |
| `CANNOT LINK EXECUTABLE` | glibc binary or wrong lib path | Reinstall the Termux package; do not mix glibc |
| `bad interpreter` | FHS shebang | `termux-fix-shebang` |
| Install removed packages | Dependency resolution | Use `--no-remove` only after inspecting; prefer a coherent upgrade |
| `repository under maintenance` | Mirror issue | Change mirror |

## Related skills

`termux` for the platform model, `termux-development` for language toolchains,
`termux-troubleshooting` for deeper diagnosis, `termux-security` for source
trust.

## References

- `references/repositories.md`: repository contents, mirrors, TUR details and
  PyPI configuration.
- `references/building.md`: build environment, package layout, patching and
  packaging workflow.
