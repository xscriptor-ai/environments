# Sources

All facts in this pack were checked against primary repositories, release notes
and the Termux wiki. Verification date: **2026-12-03**.

## Termux application and plugins

- Termux app repository and README: `https://github.com/termux/termux-app`
- Termux app releases: `https://github.com/termux/termux-app/releases`
- Termux app wiki (RUN_COMMAND, libraries, Android 5/6): `https://github.com/termux/termux-app/wiki`
- Termux:Boot: `https://github.com/termux/termux-boot`
- Termux:Widget: `https://github.com/termux/termux-widget`
- Termux:Tasker: `https://github.com/termux/termux-tasker`
- Termux:API app: `https://github.com/termux/termux-api`
- Termux:API package: `https://github.com/termux/termux-api-package`
- Termux:X11: `https://github.com/termux/termux-x11`
- Termux community docs: `https://github.com/termux/termux-community`

## Packages, repositories and tooling

- Termux packages: `https://github.com/termux/termux-packages`
- Termux packages wiki (build environment, package management, layout, mirrors):
  `https://github.com/termux/termux-packages/wiki`
- Termux tools: `https://github.com/termux/termux-tools`
- Termux services: `https://github.com/termux/termux-services`
- Termux User Repository (TUR): `https://github.com/termux-user-repository/tur`
- Package mirrors: `https://packages.termux.dev/apt/`
- Termux package builder image: `ghcr.io/termux/package-builder`

## proot and proot-distro

- proot-distro: `https://github.com/termux/proot-distro`
- proot-distro README and command reference:
  `https://github.com/termux/proot-distro/blob/master/README.md`
- proot-distro releases (v5 migration notes):
  `https://github.com/termux/proot-distro/releases`
- proot: `https://github.com/termux/proot`
- upstream proot: `https://proot-me.github.io/`

## Android platform behaviour

- Android phantom process documentation (Termux maintainer):
  `https://github.com/agnostic-apollo/Android-Docs/blob/master/en/docs/apps/processes/phantom-cached-and-empty-processes.md`
- Android process and storage behaviour changes:
  `https://developer.android.com/about/versions`
- Doze and OEM process killing: `https://dontkillmyapp.com`

## Graphical and device integration

- Termux:X11 README (flags, proot usage, preferences):
  `https://github.com/termux/termux-x11/blob/master/README.md`
- Termux:API wiki command list: `https://wiki.termux.dev/wiki/Termux:API`
- Termux storage and SAF documentation:
  `https://wiki.termux.dev/wiki/Internal_and_external_storage`
- Termux package management wiki:
  `https://wiki.termux.dev/wiki/Package_Management`
- Termux file system layout:
  `https://github.com/termux/termux-packages/wiki/Termux-file-system-layout`

## Third-party references used for cross-checking only

These are not authoritative. They were used to corroborate desktop, GPU and
launch-script patterns:

- LinuxDroidMaster/Termux-Desktops:
  `https://github.com/LinuxDroidMaster/Termux-Desktops`
- Ivon's Blog Termux desktop and VirGL articles:
  `https://ivonblog.com/`

When a third-party recipe disagrees with the Termux, proot-distro or Termux:X11
repositories, the upstream repository wins.

## Verification notes

- Termux app stable and beta versions were read from the GitHub releases API.
- proot-distro version and release notes were read from the GitHub releases API
  and the master README.
- Termux:API commands were read from the `scripts/` directory of
  `termux-api-package`.
- Termux services layout and helper scripts were read from the
  `termux-services` repository.
- Termux:X11 behaviour and flags were read from its master README.
- Termux:Boot, Termux:Widget and Termux:Tasker behaviour were read from their
  master READMEs.
