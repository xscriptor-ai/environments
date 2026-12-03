# Repositories, mirrors and TUR

## Repository layout

| Repository | Sources entry | Purpose |
|---|---|---|
| `main` | `deb https://packages.termux.dev/apt/termux-main stable main` | CLI, libraries, language runtimes, servers, most packages. |
| `x11` | `deb https://packages.termux.dev/apt/termux-x11 x11 main` | X server, desktop environments, GTK/Qt apps, Termux:X11 package. |
| `root` | `deb https://packages.termux.dev/apt/termux-root root stable` | Root-only tools (`tsu`, `sudo`, packet capture, mounts). |
| `tur` | Added by `tur-repo` | Community packages and prebuilt wheels. |

The old `science` and `games` channels are part of `main`. Their repository
packages (`science-repo`, `game-repo`) are obsolete. Remove them.

## Enabling repositories

```sh
pkg install x11-repo      # GUI and X11
pkg install root-repo     # rooted devices only
pkg install tur-repo      # community packages
pkg update
```

Disable by uninstalling the repo package and running `termux-change-repo` or by
editing the corresponding file under `$PREFIX/etc/apt/sources.list.d/`.

## Mirrors

Primary host and CDN:

- `https://packages.termux.dev/apt/...`
- `https://packages-cf.termux.dev/apt/...`

Community mirrors exist in several regions. `termux-change-repo` lists them and
rewrites the enabled sources. `termux-tools/mirrors` in the source tree contains
the canonical list.

Mirror selection advice:

- Prefer a geographically close mirror if the default is slow.
- Prefer HTTPS mirrors.
- Re-run `termux-change-repo` after a repository is added, so the new repo also
  gets the chosen mirror.
- Check `termux-info` to confirm the active URLs.

## TUR details

TUR is `termux-user-repository/tur`. Installing `tur-repo` adds its APT
components. Default components are `tur`, `tur-on-device` and `tur-continuous`;
other components are added manually.

TUR also maintains:

- `electron-tur-builder` and the `tur-electron` component for prebuilt Electron.
- `pypi-wheel-builder` and a PyPI index for Termux-compatible wheels.
- `dists` for repository publishing.

Configure pip:

```sh
python -m pip install --extra-index-url https://termux-user-repository.github.io/pypi/ <package>
```

Or persistently in `~/.config/pip/pip.conf`:

```ini
[install]
extra-index-url = https://termux-user-repository.github.io/pypi/
```

Do not report TUR package bugs to the official Termux issue tracker.

## Package naming and architecture

Termux packages are architecture-specific: `aarch64`, `arm`, `i686`, `x86_64`.
Check with:

```sh
uname -m
pkg show <name>
```

An `all` package is architecture-independent (scripts, fonts). A package built
for the wrong architecture fails at install or execution time.

The Android app may be 32-bit even on a 64-bit CPU if the ROM is 32-bit or if a
32-bit Termux build was installed. The package architecture follows the app,
not the CPU marketing name.

## Source trust

- Official packages come from Termux CI and are signed by the repository.
- TUR packages are community-built.
- `.deb` files downloaded from forums, Telegram or random sites are not trusted.
- Prefer `pkg` over manual `dpkg -i` so dependencies and upgrades stay coherent.

## Diagnostic commands

```sh
termux-info
pkg policy <name>
apt-cache policy
apt-cache show <name>
dpkg -l | grep <name>
dpkg -S /path/to/file
ls -l $PREFIX/etc/apt/sources.list.d/
```

`apt-cache policy` shows the candidate version and which repository provides it,
which is the quickest way to detect a repository that is enabled but not being
used.
