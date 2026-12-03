# Plugins and termux-tools

## App and plugin matrix

| Component | Provides | Runs commands itself |
|---|---|---|
| Termux | Terminal, bootstrap, package manager, `termux-tools` | Yes |
| Termux:API | Android API broadcast receiver plus helper | No; called by `termux-api` client |
| Termux:Boot | Boot receiver that runs `~/.termux/boot/*` | No; sends to Termux |
| Termux:Float | Floating terminal | Yes, through Termux |
| Termux:Styling | Font and color picker | No |
| Termux:Tasker | Plugin host bridge | No; sends to Termux |
| Termux:Widget | Launcher shortcuts and widgets | No; sends to Termux |
| Termux:X11 | X server and display activity | No; the `termux-x11` command talks to it |

All apps that use the `com.termux` shared UID must be signed by the same key.
Uninstalling Termux to switch sources also removes the plugins' ability to work
until they are reinstalled from the same source.

## termux-tools commands

| Command | Purpose |
|---|---|
| `pkg` | Wrapper over `apt` with Termux defaults. |
| `termux-change-repo` | Select a package mirror for each enabled repository. |
| `termux-info` | Show Termux version, Android version, architecture, prefix and mirrors. |
| `termux-setup-storage` | Request storage permission and create `~/storage` links. |
| `termux-wake-lock` | Acquire the app wake lock. |
| `termux-wake-unlock` | Release the wake lock. |
| `termux-reload-settings` | Re-read `~/.termux/termux.properties`. |
| `termux-fix-shebang` | Rewrite FHS shebangs to the Termux prefix. |
| `termux-open` | Open a file with an Android app. |
| `termux-open-url` | Open a URL in the default browser. |
| `termux-backup` | Archive `$PREFIX` (not `$HOME`). |
| `termux-restore` | Restore a prefix archive; destructive. |
| `termux-reset` | Reset the Termux installation. |
| `chsh` | Change the login shell. |
| `tudo` | Run a command in proper Termux user context (from the `tudo` package/script). |
| `sudo` | On a rooted device, run as real root (separate package). |

`pkg` understands `install`, `uninstall`, `reinstall`, `update`, `upgrade`,
`search`, `show`, `list-all`, `list-installed`, `files`, `clean`, `autoremove`
and `help`.

## Wake locks

`termux-wake-lock` takes an Android partial wake lock plus a Wi-Fi lock while the
lock is held. It is released by `termux-wake-unlock` or when the app process is
killed. It does not prevent Android from enforcing the phantom process limit or
from killing the app under memory pressure.

Use it:

- At the start of long builds, downloads and desktop sessions.
- In Termux:Boot scripts, before starting daemons.
- Not permanently for every shell if battery life matters.

## Termux:Boot

1. Install Termux:Boot from the same source as Termux.
2. Launch the app once so Android registers the boot receiver.
3. Create `~/.termux/boot/`.
4. Put executable scripts there. They run in sorted filename order.

Scripts run in a reduced environment. Use absolute shebangs and absolute paths.
Example:

```sh
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
sshd
```

To start runit services at boot:

```sh
#!/data/data/com.termux/files/usr/bin/sh
termux-wake-lock
source /data/data/com.termux/files/usr/etc/profile.d/start-services.sh
```

## Termux:Widget

- `~/.shortcuts/` holds scripts that run in a foreground terminal session.
- `~/.shortcuts/tasks/` holds scripts that run in the background and show as a
  Termux notification task.
- `~/.shortcuts/icons/` holds optional icons named `<script>.png`.
- `~/.termux/widget/dynamic_shortcuts/` holds scripts for dynamic shortcuts.

Create the directories with mode `0700` and make scripts executable. The widget
does not execute commands itself; it sends an execution intent to Termux.

## Termux:Tasker and RUN_COMMAND

Termux:Tasker and third-party apps can run commands through the
`RUN_COMMAND` intent. Requirements:

- The sender holds `com.termux.permission.RUN_COMMAND`.
- `allow-external-apps=true` is set in `~/.termux/termux.properties` when the
  executable is outside `~/.termux/tasker/`.
- The executable exists and is readable/executable by the Termux app.
- The app is exempt from battery optimisation if it must run in the background.

Scripts in `~/.termux/tasker/` do not require `allow-external-apps` and get
execute permission set by the plugin.

Example `am` invocation:

```sh
am startservice --user 0 -n com.termux/com.termux.app.RunCommandService \
  -a com.termux.RUN_COMMAND \
  --es com.termux.RUN_COMMAND_PATH '/data/data/com.termux/files/usr/bin/bash' \
  --esa com.termux.RUN_COMMAND_ARGUMENTS '-lc,echo hello' \
  --es com.termux.RUN_COMMAND_WORKDIR '/data/data/com.termux/files/home' \
  --ez com.termux.RUN_COMMAND_BACKGROUND 'true'
```

Limits: arguments and command strings are bounded by Android `ARG_MAX` (roughly
120 KB usable), and intent result data is truncated to about 100 KB. Use files
for larger data.

The reduced environment means `LD_PRELOAD` from `termux-exec` is absent. Use
absolute Termux shebangs in scripts launched this way.

## Termux:X11 plugin

The X11 app is separate from the command. Install the APK from the Termux:X11
nightly release and the `termux-x11-nightly` package from `x11-repo`. See the
`termux-x11` skill for flags, displays and lifecycle.
