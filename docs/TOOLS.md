# Toolchain and setup (Day 001)

## Verified build-environment versions

| Tool | Version / status |
|---|---|
| Godot Engine | 4.8.stable.official.6b1d9928d (standard, Compatibility renderer) |
| Blender | 4.3.2 |
| Git | 2.56.1 |
| Java | OpenJDK 21 |
| Node.js | 24.24.0 |
| npm | 11.21.3 |
| Android SDK / ADB | Not installed or tested in this build environment |
| Target device | Not connected; mobile smoke test uses Chromium touch emulation |

Tools were checked in the build workspace; this does **not** install them on your computer. Use compatible versions of the pinned toolchain and keep exact version outputs in your own project notes.

## Install on your PC
- Godot: https://godotengine.org/download/ — choose the standard Godot 4.8 release, place the executable in a known folder; import game/project.godot. For export, install the matching export templates through the editor.
- Blender: https://www.blender.org/download/ — optional until art modeling begins.
- Git: https://git-scm.com/downloads — install and configure your own name and email.
- Node: https://nodejs.org/en/download — Node 24 LTS (or compatible version meeting Vite's supported range); npm is bundled.
- Android tooling: https://developer.android.com/studio — install Android Studio or command-line tools, choose the SDK platform/build tools/platform-tools required by the specific Godot release and Android export docs. Install a compatible OpenJDK and set Android SDK Path and Java SDK Path in Godot Editor Settings. Official guide: https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html . Android export is not part of this tested artifact.

Check versions with `godot --version`, `blender --version`, `git --version`, `java -version`, `node --version`, `npm --version`, and, after SDK setup, `adb version`.

The native project uses Godot's Compatibility renderer to prioritize initial mobile and desktop compatibility. Future graphics upgrades need profiling and a device-tier strategy.
