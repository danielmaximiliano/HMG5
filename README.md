# HMG5

HMG5 is the Harbour MiniGUI development environment for Windows.

## Available package

`HMG5-5.2-NoToolchain.exe` is a lightweight source/build package. It
contains the HMG5 IDE source tree, build tools, documentation and
`build64.bat`.

The Harbour64 and MinGW64 toolchains are not included. Install the matching
toolchains separately under the HMG5 directory before compiling.

After installation, run:

```text
SOURCE\IDE_SourceCode\BuildIDE.bat
```

This rebuilds and installs both `IDE.exe` and `HMGEdit.exe` from the included
sources, including the support for folders, projects and modules whose names
contain spaces.

## License

See [LICENSE](LICENSE).
