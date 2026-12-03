# GPU acceleration

## The graphics chain

```
X11 client (container)
  -> Mesa GL/Gallium driver
    -> virgl | zink -> Vulkan | llvmpipe
      -> host Android Vulkan/GL
        -> GPU
```

Termux:X11 is display only. Acceleration requires a renderer that can talk to the
Android GPU, plus Mesa inside the container.

## Determine the device

```sh
getprop ro.hardware.egl
getprop ro.board.platform
getprop ro.hardware.vulkan
```

Common platforms:

- Qualcomm Snapdragon: Adreno GPU, Vulkan via the vendor driver.
- MediaTek: Mali GPU, Vulkan often available.
- Samsung Exynos: Mali, vendor driver.
- Google Tensor: Mali.
- Older/cheap devices: no usable Vulkan, software only.

## virglrenderer (baseline accelerated path)

Components:

- Host: `virglrenderer-android` from Termux, which provides a virtual GL server.
- Container: Mesa built with virgl support.

Steps:

```sh
# Termux
pkg install virglrenderer-android
virgl_test_server_android &

# Container
apt install -y mesa-utils libgl1-mesa-dri
glxinfo -B
```

The renderer line should show a virgl or virgl-enabled name, not `llvmpipe`.

virgl translates GL commands to the host. It does not expose Vulkan. Performance
is decent for desktop UI and modest 3D.

## Zink

Zink implements OpenGL on top of Vulkan.

```sh
export MESA_LOADER_DRIVER_OVERRIDE=zink
export GALLIUM_DRIVER=zink
glxinfo -B
```

Requirements:

- A working Vulkan driver on Android.
- Mesa built with Zink in the container.
- A GPU and driver combination known to behave.

Zink can be faster than virgl for some workloads and slower for others. Test on
the device.

## Turnip

Turnip is an open-source Vulkan driver for Adreno. It is experimental and tied to
specific kernels and Android versions. It can enable Vulkan apps where the vendor
driver is missing or broken, but it is not a supported default.

Expect:

- Crashes on some devices.
- Incomplete extensions.
- Heat and battery cost.

Keep llvmpipe and virgl as fallbacks.

## llvmpipe

Software rasterisation. Always available.

```sh
export LIBGL_ALWAYS_SOFTWARE=1
glxinfo -B
```

Use it to validate the desktop before adding acceleration, and as a permanent
fallback on devices without usable GPU support.

## Mesa configuration

Useful environment variables:

| Variable | Effect |
|---|---|
| `LIBGL_ALWAYS_SOFTWARE=1` | Force llvmpipe. |
| `MESA_LOADER_DRIVER_OVERRIDE=<drv>` | Force a Mesa driver (`zink`, `virpipe`, ...). |
| `GALLIUM_DRIVER=<drv>` | Select Gallium driver. |
| `MESA_GL_VERSION_OVERRIDE=<ver>` | Pretend a higher GL version; can break apps. |
| `MESA_GLSL_VERSION_OVERRIDE=<ver>` | Same for GLSL. |
| `vblank_mode=0` | Disable vsync for benchmarks. |

Set them in the session environment, not globally in `.profile`, unless the whole
device uses this display.

## Verification

```sh
glxinfo -B
eglinfo
vulkaninfo --summary   # if installed
```

Look for:

- `OpenGL renderer string`: should name a real GPU or virgl, not `llvmpipe`.
- `OpenGL version string`: 3.x or 4.x depending on driver.
- Vulkan devices: listed with the expected driver.

## Per-GPU notes

### Adreno (Snapdragon)

- Vendor Vulkan is usually present.
- Zink is often the best OpenGL path.
- Turnip is an option on some kernels.
- Thermal throttling is significant.

### Mali (MediaTek, Exynos, Tensor)

- Vendor Vulkan support varies.
- virgl is the safer acceleration path.
- Zink depends on a usable Vulkan driver.

### PowerVR / older GPUs

- Often no usable Vulkan.
- Treat llvmpipe as the target.

## Performance guidance

- UI and 2D benefit most from acceleration; software is tolerable for a light
  desktop.
- 3D, video and browsers need acceleration to be usable.
- Watch battery and temperature; sustained GPU use drains quickly.
- Reduce resolution and disable compositing before upgrading drivers.

## Failure matrix

| Symptom | Cause | Action |
|---|---|---|
| Always `llvmpipe` | No renderer selected | Start virgl server, set override. |
| virgl server starts then stops | Missing GPU access | Check logs, try Zink. |
| Container cannot find libEGL | Missing Mesa packages | Install `libgl1-mesa-dri` and dependencies. |
| Zink crashes | Vulkan driver bug | Use virgl or llvmpipe. |
| App shows black window | GL context failure | Run from a terminal to see the error. |
| Overheating | Sustained GPU load | Lower resolution, limit frame rate. |
