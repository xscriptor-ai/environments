# Nyx dossier

Snapshot: 2026-12-18. Repo: https://github.com/Asmodeus14/Nyx · License:
Apache-2.0 · Stars: 12 · Active (pushed 2026-12-17) · Architecture: x86_64
(nightly Rust toolchain pinned 2026-07-01) · Test laptop: Intel Comet Lake,
UHD graphics `0x9BC4`.

## What it is

"A Rust operating system that runs on a real laptop, with its own kernel, its
own Intel GPU and Wi-Fi drivers, HTTPS, and results collected from IBM's
quantum hardware." Adjacent to Kavrion: own kernel + own userland (not Linux
ABI compatible), own desktop, real-hardware driver work.

## Highlights (from README, filmed on real laptop)

- **Wi-Fi and HTTPS**: own Wi-Fi driver, DHCP lease, DNS, HTTPS via `rustls`
  on Nyx's Rust `std` port; `get google.com` over HTTPS on real hardware;
  `quantum remote jobs` collects a Bell circuit result from IBM `ibm_fez`
  quantum computer and compares with local simulator noise.
- **GL Cube**: textured spinning cube in a window rendered by Nyx's **own
  Intel Gen9 3D engine** with hand-encoded shaders, composited by the GPU;
  no software renderer fallback (if GPU driver fails, app exits); QEMU cannot
  show it (no Intel GPU). GPU self-test: device `0x9bc4`, render hangs 0/8,
  text batches 31 drawn/0 refused; first scene hang recovered by engine reset
  (cause still open, see `docs/GRAPHICS.md#debugging`).
- **Entity panel**: live tasks across 8 cores, temperature, battery via ACPI,
  backlight, brightness.
- Docs: `docs/README.md`, `docs/ARCHITECTURE.md`, `docs/GRAPHICS.md`;
  GitHub Codespaces demo boots prebuilt image in QEMU and opens desktop in
  browser; videos of hardware boot/desktop tour, terminal quantum/HTTPS.
- Own desktop/protocol (Meridian desktop, terminal, Files, QCLang studio,
  Command, image viewer, status panel); **not Linux ABI, not Wayland**.

## Lessons for Kavrion

1. **Real-hardware Intel GPU driver (Gen9, 3D engine, shaders) + compositor**
   shows the scale of native GPU work that Kavrion deliberately keeps out of
   MVP (GOP/virtio-gpu/llvmpipe now; Ferrite's OpenRM stack shows another
   path). Do not underestimate this effort.
2. **Real Wi-Fi + DHCP + DNS + rustls HTTPS stack** on a Rust OS with own
   `std` port is a useful reference for Kavrion's network/HTTPS userland
   validation on real hardware (once physical hardware phase starts).
3. Recovery from GPU engine hang + self-test/counters in panel is a good
   reliability pattern.
4. Apache-2.0: attribution-friendly.
5. Not a Linux ABI project; a source of inspiration/driver lessons, not a
   direct ABI/Wayland reference.

## Sources

- https://github.com/Asmodeus14/Nyx (`README.md`, `docs/ARCHITECTURE.md`,
  `docs/GRAPHICS.md`)
- `docs/images/`, `docs/media/`

## Source structure and patterns

Full map: [`../_shared/kernel-structures.md`](../_shared/kernel-structures.md); cross-kernel catalog: [`../_shared/design-patterns.md`](../_shared/design-patterns.md).

- Rust x86_64 OS on a real Intel laptop: own kernel/userland, own Intel Gen9 3D GPU engine, Wi-Fi driver, DHCP/DNS, rustls HTTPS, Meridian desktop, quantum terminal app; docs `docs/{README,ARCHITECTURE,GRAPHICS}.md`. Not Linux ABI/Wayland; real-hardware driver reference.
- Patterns: hand-encoded shaders on own Gen9 engine, GPU self-test counters and hang recovery, ACPI battery/thermal/backlight telemetry panel, QEMU Codespaces demo from prebuilt image.
