# HMG5 IDE and HMGEdit Fixes

This document records the reliability, compatibility and safety fixes applied to the HMG5 built-in IDE and HMGEdit during the 2026 maintenance pass.

## Scope

The changes cover:

- `IDE.exe` and `HMGEdit.exe` Harbour sources;
- the built-in editor in `ide_editor.prg`;
- the native editor implementation in `ide_editw.c`;
- project indexing and `.hbp` handling;
- build, help and diagnostic workflows.

## Data safety and build reliability

### Save failures are reported

`SaveString()` now returns the result of `HB_MEMOWRIT()`. Form and project saves report failures instead of silently continuing after a read-only, locked or unavailable file.

Generated forms, reports and new modules use the same checked save path.

### Editor close respects Cancel

The Close Editor command now asks whether modified documents should be saved before releasing the editor. Choosing Cancel keeps the editor and its buffers open.

### Report preview timeout

Report preview no longer waits forever for its semaphore. The wait pumps events and stops after 60 seconds with an actionable message.

### Stale build results are rejected

Before a build, the previous error log is removed. An executable is launched only when its timestamp proves that it was produced by the current build.

### Build parameters are preserved

HMGEdit forwards only parameters supported by the installed `BUILD64.BAT`, avoiding silently discarded legacy switches.

## Encoding and line endings

### UTF-8 conversion

When ANSI cannot represent characters, the editor offers UTF-8 with BOM and records the encoding change correctly.

### UTF-16 support

The native editor now recognizes:

- UTF-16 little endian with BOM;
- UTF-16 big endian with BOM;
- common UTF-16 little endian files without BOM;
- common UTF-16 big endian files without BOM.

The original byte order is retained when a UTF-16 document is saved, so a
big-endian file is not silently rewritten as little-endian.

The Harbour-side loader leaves NUL-containing files to the native decoder, so
valid UTF-16 BE and BOM-less UTF-16 files are not rejected prematurely.

### End-of-line preservation

Documents retain their original dominant line-ending style: CRLF, LF or CR. Saving a file no longer converts a pure LF or pure CR document unexpectedly. The status bar shows the active style.

## Project and path compatibility

### Modules with spaces

The project index removes `.hbp` quoting before checking extensions and constructing paths. Modules such as `Main principal.prg` are now indexed correctly.

### Recent projects without extension

Projects opened without typing `.hbp` are normalized before being stored in the recent-project list.

### Help paths with spaces

The HMG documentation path is quoted before it is passed to Windows file handling, so help opens correctly from installations such as `C:\Program Files\HMG5`.

### `.hbp` layout preservation

When a project is saved, comments, options, blank lines and auxiliary entries remain grouped around their original modules instead of being moved to the end of the file. Quoted source paths remain quoted for hbmk2.

The preserved blocks are matched by module name when saving, so sorting the
project list cannot attach a comment or option block to another module.

## Editor performance and safety

### Completion cache

The completion list caches the words collected for a document while the current word is being typed. The cache is invalidated when the document changes outside that context and is released with the document.

### Safe completion shortcuts

Ctrl+Space does nothing when no editor document is active. Ctrl+S now performs only the selected action: the current document or all documents with Ctrl+Shift+S.

### Bounded diagnostic text

The native editor's statistics text now handles `snprintf()` truncation correctly and always terminates the output buffer.

### Grid-test declaration

The grid self-test declares its output memory variable explicitly, removing the Harbour ambiguous-reference warnings.

### Accurate problem summary

Forms and Controls counts only real errors in its summary. Warnings remain visible in the grid but are no longer reported as errors.

### Verification and build edge cases

- The editor self-test now counts only lines beginning with `PASS`.
- Report preview uses a timed idle sleep, so its 60-second timeout is real in GUI mode.
- The stale build log is removed even when `BUILD64.BAT` is missing.
- Debug builds no longer receive a duplicate `/d` switch.
- `/cr` and `/ci` are no longer mistaken for the exact `/c` console switch.

## Verification

After each source change, `E:\HMG5\SOURCE\IDE_SourceCode\BuildIDE.bat` was executed. The script rebuilt both executables successfully:

- `E:\HMG5\IDE\IDE.exe`
- `E:\HMG5\IDE\HMGEdit.exe`

The corresponding changes were committed and pushed individually to the HMG5 repository. The final published commit for this maintenance series is `29613a6`.

## Compatibility notes

The public HMG5 IDE and HMGEdit behaviour remains unchanged for ordinary projects. The fixes add validation, preserve user data and improve support for paths, encodings and project files containing spaces.
