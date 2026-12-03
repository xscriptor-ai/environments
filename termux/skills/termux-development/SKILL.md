---
name: termux-development
description: Use when setting up language toolchains or building software in Termux: Python, Node.js, Rust, Go, C/C++, Java, Ruby, PHP, Lua, Zig; package managers (pip, npm, cargo, go, gem, composer); native extension build failures; NDK and cross-compilation; git workflows; and running tooling in Termux versus a proot container.
---

# Skill: termux-development

Language runtimes and build tooling in Termux. The common failure is assuming a
glibc/manylinux environment; Termux uses Android bionic.

## General rules

1. Install the Termux package for the runtime, not a vendor installer.
2. Native extensions need Termux build tools and often patching.
3. Prefer prebuilt wheels from TUR's PyPI index for Python.
4. Do not `curl | sh` runtime installers that assume `/usr`.
5. Keep projects in `$HOME`, not shared storage.
6. Use absolute Termux shebangs in scripts.
7. If a tool needs glibc, run it in a proot container.

## Python

```sh
pkg install python
python --version
pip install <package>
```

- `pip` is available as `pip`.
- Build native extensions: `pkg install build-essential python-dev` (some
  packages are `python` headers via `python` package; check `pkg show`).
- TUR wheel index:
  ```sh
  pip install --extra-index-url https://termux-user-repository.github.io/pypi/ <pkg>
  ```
- Many binary wheels on PyPI are manylinux/glibc and will not load. Look for
  `aarch64` Android wheels or build from source.
- Virtual environments: `python -m venv ~/venv`, then `source ~/venv/bin/activate`.

## Node.js

```sh
pkg install nodejs
node --version
npm install -g <tool>
```

- `nodejs-lts` may be available as a separate package.
- Native modules built with `node-gyp` need a compiler and headers; some fail.
- Prebuilt binaries for Linux glibc do not run. Rebuild or use a pure-JS
  alternative.
- TUR hosts Electron and some prebuilt tooling.

## Rust

```sh
pkg install rust
rustc --version
cargo --version
```

- Or use `rustup` if you need toolchain selection, but ensure the linker targets
  Android.
- `cargo install` builds from source; slow but usually works for pure Rust.
- Crates with C dependencies need `clang`, `make` and the library packages.
- For cross-compiling to Android from a PC, use the NDK; see below.

## Go

```sh
pkg install golang
go version
```

- Pure Go builds work.
- `CGO_ENABLED=1` needs a C compiler and Android-compatible libraries.
- `GOOS=android` is not a desktop target; build for the device architecture.
- Cross-compile for Android on a PC with the NDK and
  `GOOS=android GOARCH=arm64`.

## C and C++

```sh
pkg install clang make cmake ninja pkg-config
clang --version
```

- The Termux toolchain targets bionic.
- Use `pkg-config` for library flags; headers live under `$PREFIX/include`.
- Linking against Android system libraries by absolute path is fragile.
- `termux-elf-cleaner` may be needed for binaries you distribute.
- For NDK-based projects, set `CC`, `CFLAGS`, `LDFLAGS` to the NDK clang
  wrappers.

## Java

```sh
pkg install openjdk-17        # or openjdk-21 where available
java -version
```

- Use the packaged JDK. Android's `dalvik`/`art` is not a desktop JVM.
- Maven/Gradle need network and may assume FHS; the container path is more
  reliable for Android app builds.
- For Android SDK builds, a PC with the full SDK/NDK is strongly preferred.

## Ruby, PHP, Lua, Zig

```sh
pkg install ruby
pkg install php
pkg install lua54
pkg install zig
```

- Native gems need `clang` and development headers; some fail.
- PHP extensions are available as `php-*` packages.
- Zig ships its own toolchain; it can cross-compile but Android targets need the
  NDK sysroot.

## Native extension failures

Typical error: `cannot find -l<lib>` or `Python.h: No such file`.

Checklist:

1. Install the `-dev` package for the library (`pkg search <lib>`).
2. Install `build-essential` or `clang make`.
3. Install language headers (`python`, `nodejs` includes, etc.).
4. Use `pkg-config --cflags --libs <lib>`.
5. If the package hardcodes `/usr`, patch or use a container.
6. Prefer a TUR prebuilt wheel.

## Git

```sh
pkg install git
git config --global user.name "Name"
git config --global user.email "you@example.com"
```

- SSH keys: `ssh-keygen`, add the public key to the host.
- Credential helper: use `git config credential.helper store` only with care, or
  use SSH.
- Repositories with executable hooks belong in `$HOME`; shared storage blocks
  execution.

## Termux vs container for development

| Task | Termux | Container |
|---|---|---|
| Scripting, Python, Node, Go, Rust | Good | Good |
| glibc-only binaries | Poor | Good |
| Android SDK/Gradle | Limited | Better |
| Docker/Podman | No | No |
| Native GUI dev | Limited | Better with X11 |
| Quick edits and git | Excellent | Works |

Use Termux for the daily loop and a Debian/Ubuntu container for glibc-dependent
toolchains.

## NDK cross-compilation

On a PC:

```sh
export NDK=$HOME/Android/Sdk/ndk/<version>
export TOOLCHAIN=$NDK/toolchains/llvm/prebuilt/linux-x86_64
export CC=$TOOLCHAIN/bin/aarch64-linux-android<api>-clang
export CXX=$TOOLCHAIN/bin/aarch64-linux-android<api>-clang++
export AR=$TOOLCHAIN/bin/llvm-ar
export RANLIB=$TOOLCHAIN/bin/llvm-ranlib
```

Use the API level matching the minimum Android you support. Build artifacts for
the device architecture; test on the device.

## Reference

See `references/toolchains.md` for per-language package names, environment
variables, known build issues and container fallbacks.
