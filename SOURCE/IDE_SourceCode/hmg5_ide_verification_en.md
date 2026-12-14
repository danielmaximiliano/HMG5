# HMG5 IDE: verification of the applied fixes

Purpose: a second agent can contrast this against its own changes, task by task.
Scope: the original and the new version of the nine files, compared with diff and the successful `BuildIDE.bat` builds. Runtime-only conclusions remain marked `[CONFIRM]`.

No comment in the new versions marks any finding as false, and no change reverts one.

## Verdicts, task by task

T1 SaveString ignores the result of HB_MEMOWRIT - FIXED.
SaveString now returns HB_MEMOWRIT (IDE_SourceCode.prg:42555-42558). Form, project, generated-form, generated-report and generated-module paths report failures instead of continuing as if the file were saved.

T2 iif in the close action - FIXED.
ide_editor.prg:134 now calls IDE_EdCloseWin, defined at 549-554, which runs IDE_EdCanClose before the Release.

T3 semaphore wait with no timeout - FIXED.
The wait uses `hb_idleSleep(0.1)` while pumping events and stops after 60 seconds. The timeout is real in GUI mode.

T4 build success decided by error.log - FIXED.
The stale log is erased before checking or launching `BUILD64.BAT`; the executable is validated by its timestamp.

T5 build parameters discarded - FIXED for the supported switches.
NewBuild forwards `/d` and `/c`, does not pass unsupported legacy selectors, and removes a duplicate `/d` when debugger mode already supplies it.

T6 UTF-8 saved without BOM - FIXED.
ide_editor.prg:424-426 sets D_BOM := .T. when the file moves to UTF-8, and the message says so.

T7 ambiguous reference _IDE_GridTestOut - FIXED.
MEMVAR before the PUBLIC (1521-1522); the other use already had one (1547). Recompile and confirm IDE_SourceCode.prg emits no W0001 or W0002.

T8 line endings normalised silently - FIXED, with a caveat.
The C counts CRLF, LF and CR separately (2706-2730) and returns a fourth value (2767); the default in GETBYTES is 1 or 2 from bCRLF (2778). ide_editor.prg indexes { "CRLF", "LF", "CR" }[ D_EOL ] at 295 and passes D_EOL at 413, 426 and 788, so the numbering matches: the C returns 1 for CRLF, 2 for LF, 3 for CR.
Caveat: a file with mixed endings still collapses to the dominant style.
Note for the corrections document: it numbered the endings 0, 1, 2 and the code uses 1, 2, 3. The code is internally consistent; the document is the one that can mislead a reader.

T9 UTF-16 detection - FIXED.
Big endian with BOM (2607) and the no-BOM case solved by counting zeros over 512 bytes (2618-2652), instead of the four byte probe the document proposed. The Harbour-side load check no longer rejects NUL-containing files before the C decoder runs.
The original endian is stored with the document and used again when saving, so UTF-16 BE is not rewritten as LE.

T10 prjindex does not unquote - FIXED.
prjindex.prg:83-88 unquotes before testing the extension, with a static copy of the helper at 103-109 instead of removing STATIC from ide_buildlog: equivalent.

T11 autocompletion scans the whole file per word - FIXED, equivalent.
Cache per document and per word start (428-431, 1731-1744, 1811-1819), cleared when the text changes with the list closed (2082) and on load and close (2750, 2142). The scan and the sort are gone; the list is still copied into the host on every keystroke, so the stall shrinks but does not disappear.

T12 docpath without quotes - FIXED (1448).

T13 hmgedit extension test - FIXED (209, != instead of ! and ==).

T14 ide_project extension test - FIXED (168, same change).

T15 ShellExecute with six arguments - VERIFIED (hmgedit.prg:186). The HMG5 wrapper uses the expected six-argument form.

T16 .hbp line order - FIXED.
IDE_HbpBlocks in ide_buildlog.prg:58-67, stored by IDE_SourceCode.prg:30391, and matched by module name when SaveProject writes the file. Sorting the project list no longer moves a block to another module. IDE_HbpLines no longer trims (51-55), so blank lines and indentation survive.

T17 iif on completion and on Ctrl+S - FIXED.
149 now calls IDE_EdCompleteWord (555-560); 328-334 uses IF / ELSE for Ctrl+S.

T18 snprintf bound in IDEED_HLSTATS - FIXED (3320-3334).

T19 error counter in formsctl - FIXED (110-114, FOR EACH instead of iif).

## Follow-up status

The additional defects identified by the audit were corrected in subsequent commits:

- editor self-test PASS/FAIL count: `5d14e21`;
- preview timing: `1e95445`;
- stale build-log cleanup: `2f7cf5d`;
- UTF-16 endian preservation: `2ec4b81`;
- duplicate debugger switch: `b6be036`.
- UTF-16 prevalidation, exact `/c` token parsing, HBP block matching and generated-file save checks: `3d060a3`.

The remaining SaveString callers are legacy paths that do not currently report their result; the form and project save paths, which can damage user work, do check and report failures.

## Open questions

- Does build64.bat accept only /d and /c? The comment at 40016 asserts it and nothing in these files proves it.
- Does HMG_LEN count characters or bytes? If characters, OpenProject (around 30409) and TranslateLog (32162) mix units with HB_ULEFT and HB_URIGHT.
- The HMG5 signature of ShellExecute (T15).
