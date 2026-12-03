# Signal 9 and the process killers

## What signal 9 means

`SIGKILL` cannot be caught. When Android reports "Process completed (signal 9) -
press Enter", the kernel or `lmkd` killed the process. Reasons:

1. Phantom process killer.
2. Low-memory killer (OOM).
3. Excessive CPU usage killer.
4. OEM battery/background restrictions.

## Phantom process killer

Android 12 introduced a limit on the number of "phantom" child processes (proz
children of an app without a visible activity). Exceeding the limit kills them
with signal 9. The default limit is about 32.

### Android 12

No user-facing toggle. Options:

```sh
# adb, no root
adb shell device_config put activity_manager max_phantom_processes 2147483647
adb shell device_config set_sync_disabled_for_tests persistent

# verify
adb shell device_config get activity_manager max_phantom_processes
```

The setting may reset on reboot depending on the ROM. Reapply after boot.

With root:

```sh
su -c 'device_config put activity_manager max_phantom_processes 2147483647'
su -c 'device_config set_sync_disabled_for_tests persistent'
```

### Android 12L and 13

Developer options includes "Disable child process restrictions". Enable it.
The same `device_config` commands also work.

### Android 14

Developer options includes "Disable child process restrictions". Enable it.

### Android 15 and later

Behaviour varies by OEM. The Developer options toggle is usually present. Check
the current value with `device_config get activity_manager max_phantom_processes`
and consult the device's documentation.

## Excessive CPU killer

Android may kill processes that use too much CPU in the background. Mitigations:

- Keep the foreground notification visible.
- Use a wake lock during heavy work.
- Reduce parallelism.
- Avoid long-running background builds; run them while the app is in the
  foreground or accept restarts.

## OOM killer

Check memory:

```sh
cat /proc/meminfo
dumpsys meminfo 2>/dev/null | head
logcat -d | grep -i lmkd | tail
```

Mitigations:

- Close other apps.
- Reduce build parallelism (`-j1` or `-j2`).
- Use a smaller container or image.
- Avoid swap assumptions; Android manages memory differently.

## OEM restrictions

Vendors add their own killers:

- Xiaomi/MIUI: battery saver, "MIUI optimization", autostart.
- Samsung: "Put unused apps to sleep", battery optimisation.
- Huawei: "App launch" management.
- OnePlus/Oppo/Vivo: aggressive background limits.

For each vendor, disable app sleeping and enable autostart for Termux and its
plugins. These settings live outside stock Android and change between versions.

## Verify the kill reason

```sh
logcat -d | grep -iE 'lmkd|lowmemorykiller|phantom|kill' | tail -n 100
```

Look for the package name and the reason. `lmkd` lines include the oom score and
reason; phantom kills mention the process limit.

## Practical settings for heavy work

1. Battery optimisation: Unrestricted for Termux.
2. Developer options: child process restrictions disabled (Android 12L+).
3. Wake lock: `termux-wake-lock`.
4. Foreground notification visible.
5. Vendor autostart and sleep settings disabled.
6. Lower parallelism for builds.
7. Keep storage above the low threshold.

## Do not

- Do not set SELinux permissive to "fix" kills; it does not help and weakens the
  device.
- Do not run builds as root; it breaks ownership.
- Do not assume a kill means a bug in your script; check `logcat` first.
