# Toolchains reference

## Package names

| Language | Install | Version command |
|---|---|---|
| Python | `pkg install python` | `python --version` |
| Node.js | `pkg install nodejs` | `node --version` |
| Rust | `pkg install rust` | `rustc --version` |
| Go | `pkg install golang` | `go version` |
| C/C++ | `pkg install clang make cmake ninja pkg-config` | `clang --version` |
| Java | `pkg install openjdk-17` | `java -version` |
| Ruby | `pkg install ruby` | `ruby --version` |
| PHP | `pkg install php` | `php --version` |
| Lua | `pkg install lua54` | `lua -v` |
| Zig | `pkg install zig` | `zig version` |
| Git | `pkg install git` | `git --version` |
| Build basics | `pkg install build-essential` | |

Additional useful packages: `pkg-config`, `autoconf`, `automake`, `libtool`,
`bison`, `flex`, `pkgconf`.

## Python specifics

- `pip install` builds from source when no matching wheel exists.
- Many PyPI wheels are `manylinux` (glibc) and fail with
  `invalid ELF header` or missing `libc.so.6`.
- TUR PyPI index provides Android wheels:
  `https://termux-user-repository.github.io/pypi/`.
- `pip install --no-binary :all:` forces source builds; slower but avoids
  incompatible wheels.
- Some packages need `RUSTFLAGS`/`CFLAGS` when building extensions.
- `psycopg2`, `cryptography`, `numpy`, `pandas` have TUR builds or need care.

Pip config:

```ini
[global]
extra-index-url = https://termux-user-repository.github.io/pypi/
```

## Node.js specifics

- `node-gyp` needs `python`, `make` and `clang`.
- Prebuilt `.node` binaries for `linux-x64`/`linux-arm64` are glibc and will not
  load.
- Pure-JS packages are portable.
- Global installs go under `$PREFIX/lib/node_modules`; keep the PATH entry that
  `pkg` sets.
- TUR provides Electron and some browser tooling.

## Rust specifics

- `cargo` uses `cc` to link; ensure `clang` is installed.
- `cargo install` for binary crates is usually fine if dependencies are pure Rust
  or have vendored C.
- `openssl-sys` needs `openssl` and `pkg-config`.
- Cross-compiling from a PC: use `cargo-ndk` with the NDK for Android targets.

## Go specifics

- `CGO_ENABLED=0` gives static pure-Go binaries.
- With cgo, set `CC` to a compiler that targets the device.
- `GOOS=linux GOARCH=arm64` produces a Linux binary, not an Android binary; test
  carefully, since bionic differs.
- For Android-specific builds, use `GOOS=android` with the NDK and `cgo`.

## C/C++ specifics

- Include paths: `$PREFIX/include`.
- Library paths: `$PREFIX/lib`.
- Use `pkg-config` rather than hardcoded flags.
- Avoid linking `/system/lib/libc.so`; use bionic through the compiler.
- Some GNU extensions are missing; patch code or use `-D_GNU_SOURCE` carefully.
- `termux-elf-cleaner` strips unsupported ELF sections for distribution.

## Java specifics

- Packaged OpenJDK runs headless and with AWT/Swing depending on the build.
- Android app builds need the Android SDK and Gradle; a PC is recommended.
- `JAVA_HOME` should point at `$PREFIX/opt/openjdk` or the package's reported
  path; check `pkg show openjdk-17`.

## Ruby specifics

- Native gems need `clang`, `make` and headers.
- `gem install` may try to build extensions; failures usually mean a missing
  `-dev` package.
- Bundler works; keep the Gemfile.lock for reproducibility.

## PHP specifics

- Install extensions as packages, for example `php-fpm`, `php-pdo`, `php-mbstring`
  where available.
- `composer` can be installed as a PHAR; ensure the `php` binary is on PATH.

## Lua and Zig

- Lua: `lua54`, `luajit` may be available. LuaRocks can build C modules.
- Zig: ships a complete toolchain; `zig cc` can cross-compile, but Android
  targets need the NDK sysroot and correct target triple.

## Environment variables

| Variable | Use |
|---|---|
| `CC`, `CXX` | Compiler selection. |
| `CFLAGS`, `CXXFLAGS`, `LDFLAGS` | Build flags. |
| `PKG_CONFIG_PATH` | Extra `.pc` files. |
| `JAVA_HOME` | JDK location. |
| `GOROOT`, `GOPATH` | Go paths. |
| `CARGO_HOME`, `RUSTUP_HOME` | Rust paths. |
| `PIP_EXTRA_INDEX_URL` | TUR wheel index. |
| `NODE_PATH` | Extra Node module paths. |

## Container fallback

If a toolchain insists on glibc:

```sh
proot-distro install debian:12 --name dev
proot-distro login dev
apt install -y build-essential python3 nodejs rustc cargo golang
```

Bind the project:

```sh
proot-distro login dev --bind ~/projects:/projects --work-dir /projects/app
```

Use git in Termux and run glibc-only builds in the container.
