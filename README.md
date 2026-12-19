# Xscriptor Environments

Environment packs for AI coding assistants: agents, skills, commands, and docs for desktop environments, Rust kernel engineering, interactive 3D web and marketing operations.

Each environment is a self-contained folder with its own `README.md` index.

## Environments

| Environment | Content |
|---|---|
| [hyprland](hyprland/) | Hyprland v0.56.x (Lua config era): 13 specialized agents, 9 deep-reference skills, 2 commands, and an October 2026 state-of-the-world dossier. |
| [niri](niri/) | niri 26.04 (KDL config) plus the Hyprland to niri migration layer: 10 specialized agents and 15 deep-reference skills (niri core and config/IPC/tooling mapping). |
| [archiso](archiso/) | Arch-based distro building (October 2026, archiso 91, pacman 7.1, mkinitcpio 42, Calamares 3.4.3, archinstall 4.5) plus the X Linux (xlnux) project layer: 19 specialized agents, 6 deep-reference skills, 6 commands, and state-of-the-world + distro blueprint + sources + xlnux project map dossiers. |
| [design-arsenal](design-arsenal/) | Design arsenal (October 2026): image pipeline (ImageMagick, libvips, FFmpeg, Real-ESRGAN), mobile→desktop wallpaper craft, 118 palettes, 32 SVG gradients, 13 patterns, 7 safe-zone guides, 6 agents, 6 deep-reference skills, 4 commands, 16 full guides, 12 resource catalogs, licensing and provenance. |
| [three-atlas](three-atlas/) | Three.js / interactive 3D web (r187): 23 deep-reference docs, 8 skills, 6 agents, 4 cheatsheets, 3 checklists, 4 resource catalogs, 2 runnable Vite templates (vanilla and React Three Fiber), plus GLSL/TSL shader, loader, interaction, and performance patterns. |
| [termux](termux/) | Termux on Android (app 0.118.3, proot-distro 5.11.0, December 2026): 14 deep-reference skills, 10 specialized agents, 5 commands, and a state-of-the-world + recipes + sources dossier. Covers packages and TUR, storage and SAF, runit services, Termux:API, Termux:X11 desktops, GPU acceleration, proot-distro v5 and image builds, networking, development toolchains, automation, troubleshooting, and security. |
| [marketing](marketing/) | Marketing operations (December 2026): 8 specialized agents, 7 deep-reference skills, 8 commands, 7 working templates and quick-reference docs for metrics reading, product information, market research, ads management, infoproduct creation and landing pages. |
| [kernels](kernels/) | Rust kernels for Linux ABI + desktop (December 2026): Kavrion/X Linux project layer (6 agents, `kavrion-kernel` skill) and prior-art research on Ferrix, Ferrite, Rux, Zinnia, Asterinas, Scarlet, justOS and others (`rust-kernel-prior-art` skill + scout agent), with per-kernel folders, source-structure maps, design-pattern catalog, cross-kernel matrix, Wayland requirements, license notes and refresh scripts. |

## Adding an environment

1. Create a folder at the root, e.g. `my-env/`.
2. Include a `README.md` that indexes the environment and links its documents.
3. Add a row to the table above.
4. Keep each pack self-contained: relative internal links and cited sources.

## License

- Code (scripts and tooling): [GPL-3.0-or-later](LICENSE)
- Documentation, environment packs and content: [CC BY-SA 4.0](LICENSE-CONTENT)

Reuse and redistribution are welcome under those terms. Attribution is
required; see [NOTICE](NOTICE) for the preferred credit and the
attribution-preservation term for code (GPL-3.0 §7(b)).

Third-party assets bundled under `design-arsenal/` keep their original
licenses, documented in
[`design-arsenal/licenses/README.md`](design-arsenal/licenses/README.md).
