# SAF, scoped storage and file exchange

## Why SAF exists

The Storage Access Framework lets a user grant an app access to a specific
document or directory without granting broad storage permission. The app
receives a content URI such as:

```
content://com.android.externalstorage.documents/tree/primary%3ADocuments
content://com.android.externalstorage.documents/document/primary%3ADownload%2Ffile.pdf
```

Termux:API wraps common SAF operations.

## SAF commands

### Pick a file

```sh
termux-storage-get ~/incoming.dat
```

The user sees the Android picker. The selected content is copied to the given
destination path. This is the safest way to import a single file from another
app's storage.

### Inspect

```sh
termux-saf-ls 'content://.../tree/primary%3ADocuments'
termux-saf-stat 'content://.../document/primary%3ADocuments%2Fnotes.txt'
termux-saf-dirs
```

### Read and write

```sh
termux-saf-read 'content://.../document/primary%3ADocuments%2Fnotes.txt'
termux-saf-write 'content://.../document/primary%3ADocuments%2Fnotes.txt' < notes.txt
```

### Create and remove

```sh
termux-saf-mkdir 'content://.../tree/primary%3ADocuments' subdir
termux-saf-create 'content://.../tree/primary%3ADocuments' new.txt text/plain
termux-saf-rm 'content://.../document/primary%3ADocuments%2Fold.txt'
```

`termux-saf-managedir` manages a whole directory tree when the user grants a
tree URI.

## When to use SAF instead of `~/storage`

Use SAF when:

- The file is in another app's private storage.
- Android 11+ blocks the direct path.
- You need a user-mediated import/export.
- You want per-file authorization rather than broad storage permission.

Use `~/storage` when:

- The file is in a standard media collection.
- You have storage permission and the path is stable.
- You are exchanging media or documents, not executables or containers.

## Scoped storage details

- Apps cannot freely browse `/sdcard` on Android 11+ unless they hold broad
  permission or use SAF.
- `Android/data` and `Android/obb` are restricted; other apps' directories are
  not available.
- Direct file paths for media still work through MediaStore for many cases, but
  the canonical modern API is SAF/content URIs.
- Deleting or moving files owned by other apps requires SAF or the MediaStore
  APIs.

## File provider behaviour

Termux exposes `$HOME` to other apps through a content provider. `$PREFIX` is not
exposed. `termux-open <path>` works for files under `$HOME` and shared storage.
For files outside those roots, copy them into `$HOME` first.

## Import/export patterns

### Import an Android download

```sh
cp ~/storage/downloads/archive.zip ~/
```

or, if the path is not accessible:

```sh
termux-storage-get ~/archive.zip
```

### Export a report

```sh
cp ~/reports/report.pdf ~/storage/downloads/
termux-media-scan ~/storage/downloads/report.pdf
```

`termux-media-scan` makes the file visible to the Android gallery and media
apps immediately.

### Share via an app

```sh
termux-share -a send ~/reports/report.pdf
```

## Permissions matrix

| Operation | Permission / mechanism |
|---|---|
| Read/write standard shared directories | Storage permission via `termux-setup-storage` |
| Pick a document | SAF picker, no broad permission |
| Access another app's private files | SAF only |
| Open a file in another app | `termux-open` provider |
| Scan a new media file | `termux-media-scan` |
| Camera/location/microphone | Termux:API runtime permissions |
| Write to `Android/data` | Generally unavailable |

## Failure modes

| Symptom | Cause | Fix |
|---|---|---|
| `Permission denied` on `/sdcard` | Storage permission missing or revoked | `termux-setup-storage`, re-grant in Settings |
| Files appear only after a delay | MediaStore has not scanned them | `termux-media-scan` |
| `~/storage` links broken | Permission revoked or symlinks removed | Re-run `termux-setup-storage` |
| SAF command hangs | Termux:API app missing or not permitted | Install the app, grant permissions |
| File not visible to another app | It lives in `$PREFIX` or app-private storage | Copy to `$HOME` or shared storage |
| `Operation not permitted` on execute | File is on shared storage | Move it into `$PREFIX` or `$HOME` |
