# Building MeshCore Open

Build instructions copied from the upstream MeshCore Open README (as of the December 2026 merge; check upstream for changes), kept here because this fork's README is in Norwegian. The LA8DKA builds themselves are made by `.github/workflows/hes-build.yml`.

## Getting Started

## Prerequisites

- Flutter SDK at exactly the version in `pubspec.yaml` under `environment.flutter`. `flutter pub get` refuses any other version; run `flutter upgrade` or check out that release.
- Android Studio / Xcode (for mobile development)
- A MeshCore-compatible LoRa device

## Build from source

1. **Clone the repository**

   ```bash
   git clone https://github.com/zjs81/meshcore-open.git
   cd meshcore-open
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run the app**

   ```bash
   flutter run
   ```

## Building without ONNX Runtime

ONNX Runtime (ORT) runs only the [image message](image-messages.md) codec, and every platform build fetches it: Linux and Windows from GitHub releases, Android from Maven Central, iOS and macOS from CocoaPods/SwiftPM. If those downloads fail, build without it:

```bash
scripts/onnx.sh off      # stub flutter_onnxruntime, then flutter pub get
flutter build apk --release   # or linux, windows, ios, macos
scripts/onnx.sh on       # back to the default build
```

`off` writes a git-ignored `pubspec_overrides.yaml` that points `flutter_onnxruntime` at the pure-Dart stub in `third_party/flutter_onnxruntime_stub`, so no native plugin or ORT library is built, downloaded or bundled. On Windows without bash, create that file by hand:

```yaml
dependency_overrides:
  flutter_onnxruntime:
    path: third_party/flutter_onnxruntime_stub
```

Image messages are then unavailable: the app cannot send them or reconstruct received ones, and Settings says the build has no ONNX Runtime. Everything else is unchanged. While the override is active, `flutter pub get` also rewrites the committed plugin registrants (`linux/`, `windows/`, `macos/Flutter/`); switch back before committing. Linux builds in CI (`.github/workflows/build.yml`) currently use this mode because the ORT Linux release downloads are unavailable.

## Linux AppImage

`flutter build linux --release` produces the regular Flutter bundle and an
AppImage on supported Linux architectures. The x86_64 artifact is
`build/linux/x64/release/meshcore-open-x86_64.AppImage`; the ARM64 artifact is
`build/linux/arm64/release/meshcore-open-aarch64.AppImage`. Debug and Profile
builds do not produce AppImages.
Both use Ubuntu 24.04 as the packaging baseline; older distributions are not
guaranteed.

For a bundle-only build, including other architectures:

```bash
MESHCORE_BUILD_APPIMAGE=0 flutter build linux --release
```

On Ubuntu 24.04, install the packaging prerequisites alongside Flutter's build
dependencies:

```bash
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev \
   librsvg2-dev libgirepository1.0-dev libgtk-3-bin libgdk-pixbuf2.0-bin \
   libgdk-pixbuf-2.0-dev dpkg-dev patchelf binutils curl jq file desktop-file-utils xdg-user-dirs libgpg-error0
```

The build automatically downloads checksum-verified architecture-matched
linuxdeploy, its GTK plugin, appimagetool, and an AppImage runtime. Pins are in
`scripts/appimage-tools.json`; the cache is under
`${XDG_CACHE_HOME:-$HOME/.cache}/meshcore-open/appimage/`. Packaging can reuse
valid cached tools offline, but Flutter dependencies and native-library
downloads must also be available. A packaging failure fails the enabled build,
without publishing a stale image as a new artifact.

GitHub Actions builds ARM64 on a native `ubuntu-24.04-arm` runner. Flutter's
Linux release SDK archive is x64-only, so that job bootstraps the pinned Flutter
release from its source revision in `scripts/appimage-tools.json`. Flutter does not support x64-to-ARM64 Linux
cross-builds; use an ARM64 Linux host to build the ARM64 bundle locally. The
ARM64 AppImage is CI-built and hardware validation on a Raspberry Pi 5 is still
needed for graphics, BLE, USB and inference behavior.

Hosts with newer glibc than the pinned baseline (2.39 for Ubuntu 24.04),
including Ubuntu 26.04 runners under `ubuntu-latest`, use the same isolated
Ubuntu rebuild as Nix. A usable Podman or Docker engine is required on those
hosts. Rootless Podman preserves your UID/GID with `--userns=keep-id`, so the
container can write the host-owned output and cache directories. The original
native bundle is retained. Custom targets, obfuscation and split-debug-info
require a bundle-only build when container rebuilding is needed.

The image includes Flutter assets, native plugins, ONNX Runtime and the
transitive redistributable runtime libraries. Packaging audits every bundled
ELF and fails if a portable dependency resolves from the build host instead of
the AppDir. Host display-stack libraries (X11/XCB/Wayland) and graphics drivers
remain external so they stay ABI-compatible with the system's EGL/GL driver.
The image also relies on host glibc/the ELF loader, BlueZ services and USB
permissions; downloaded inference models and user data are not included. The
GTK packaging plugin uses X11, so Wayland sessions need XWayland. The host needs
compatible graphics libraries (`libgl1`, `libegl1`, and `libgles2` on Ubuntu).
Launch normally, or without
FUSE by extracting:

```bash
./build/linux/x64/release/meshcore-open-x86_64.AppImage --appimage-extract-and-run
```

## Linux with Nix

Enter the development shell from the repository root:

```bash
nix develop
flutter --version
pkg-config --exists gtk+-3.0 glib-2.0 gio-2.0 sysprof-capture-4
flutter pub get
flutter build linux --debug
flutter build linux --profile
```

The shell does not provide Flutter, because `pubspec.yaml` pins an exact
release that nixpkgs may not package yet. Put that Flutter SDK on PATH before
entering the shell; the shell warns when it is missing or the wrong version.
The Linux shell provides wrapped Clang
compilers, native headers and libraries, and Sysprof capture development files.
Android SDK warnings do not prevent Linux builds.

Release AppImage builds inside `nix develop` require a usable Podman or Docker
engine on the host. The install hook automatically rebuilds in a pinned Ubuntu
container to avoid shipping Nix store dependencies, while keeping the native
Nix bundle intact. The first build downloads a container image and Flutter SDK;
later builds reuse the image and dependency caches. No privileged package
installation is performed on the host. The container uses the SDK pin in
`scripts/appimage-tools.json` and the current source tree, including local
changes and the resolved `pubspec.lock`. Custom Dart defines and build
name/number are forwarded; custom targets, obfuscation and split-debug-info
require a bundle-only build. Use `MESHCORE_BUILD_APPIMAGE=0` to opt out when no
container engine is available. On NixOS, use the distribution's `appimage-run`
support when needed to launch downloaded AppImages.

If an SDK or toolchain update leaves CMake using an old compiler or install
prefix, remove the affected generated cache, for example
`rm -f build/linux/x64/profile/CMakeCache.txt`, and rebuild. If widget tests
report that `ink_sparkle.frag` cannot be decoded after an SDK update, remove
the generated `build/unit_test_assets` directory and rerun `flutter test`.

Launch the profile bundle from a graphical session (replace `x64` with `arm64`
on ARM Linux):

```bash
build/linux/x64/profile/bundle/meshcore_open
```

To record with Sysprof, launch the app through the recorder and press Ctrl+C
when finished. Use a new capture filename for each recording:

```bash
sysprof-cli meshcore.syscap -- build/linux/x64/profile/bundle/meshcore_open
sysprof meshcore.syscap
```

CPU stack sampling requires host support for kernel perf events and appropriate
permissions, potentially through the Sysprof system service and polkit. The Nix
shell supplies tools and libraries, not system services or permission changes.
If Sysprof reports `Permission denied` opening perf events, ask the host
administrator to configure profiling access. A file being created does not
prove CPU samples were recorded; check the recording diagnostics and contents.
For an unprivileged capture smoke test only, use
`sysprof-cli --no-sysprofd --no-perf smoke.syscap -- build/linux/x64/profile/bundle/meshcore_open`;
this intentionally excludes CPU stack sampling.

To update the package pin, run `nix flake update nixpkgs`, review the lockfile
diff, and repeat both Linux builds, analysis, and tests before committing it.
Keep the updated lockfile with the shell configuration for reproducibility.

## Web (self-host)

Use a Chromium browser for Bluetooth and USB, or Firefox on a computer for USB. Device APIs are origin-gated, so serve the build over HTTPS.

```bash
flutter precache --web
dart run scripts/web_fallback_fonts.dart
flutter build web --release --no-web-resources-cdn
```

Then serve `build/web/` from your own host. See [install/web](https://meshcoreopen.org/install/web/) for browser support and caveats.

The app then loads its rendering engine and all its fonts from your host, so visitors' browsers never contact Google's servers. The script downloads the fallback fonts Flutter would load from `fonts.gstatic.com` (emoji and scripts such as Chinese, Japanese, Korean, Arabic or Thai) into `web/fallback-fonts/`, checked against the SHA-256 checksum list in `scripts/web-fallback-fonts.json` (see [troubleshooting](troubleshooting.md#text-shows-as-boxes-in-the-browser)).

When the Flutter pin in `pubspec.yaml` changes, CI fails until the checksum list matches the new release:

1. With the new Flutter on PATH, run `flutter precache --web`.
2. Run `dart run scripts/web_fallback_fonts.dart --update` to rewrite the checksum list in `scripts/web-fallback-fonts.json`.
3. Run `dart run scripts/web_fallback_fonts.dart`, then check emoji and Chinese text in a web build.
4. Commit the checksum list with the new pin.

In browsers without a built-in QR code reader, such as Firefox, the QR scanners use the zxing-wasm decoder from `web/zxing-wasm/` (see its [README](../web/zxing-wasm/README.md)), served from your host instead of jsDelivr. They work without internet access as long as your host is reachable, or once the decoder has loaded or is cached.

## Building for Release

**Android APK:**

```bash
flutter build apk --release
```

**iOS:**

```bash
flutter build ios --release
```

**GitHub Releases:**

Pushing a release tag (`BETA-*`, `PRE-BETA-*`, `Alpha*`, `RELEASE-*`, or
`v*`), or publishing a GitHub Release with a new tag, runs CI and attaches
these files to that tag's release:

- `meshcore-open-<version>-linux-x86_64.AppImage`
- `meshcore-open-<version>-linux-aarch64.AppImage`
- `meshcore-open-<version>-windows-x64.zip`
- `meshcore-open-<version>-macos.zip` (unsigned, built without ONNX Runtime)
- `meshcore-open-<version>-web.zip` (the web build, for self-hosting)
- `meshcore-open-nix-flake.tar.gz`, a Nix flake that installs that release's
  AppImage on x86_64 and aarch64 Linux:
  `nix run "https://github.com/zjs81/meshcore-open/releases/download/<tag>/meshcore-open-nix-flake.tar.gz"`
- `SHA256SUMS.txt`, the checksums of the files above

A platform that fails to build is left out and the rest are still attached.
If the tag has no release yet, CI creates one with generated notes. CI then
adds a Downloads section with the web app and Nix links to the release notes,
and redeploys GitHub Pages so the hosted web app at
<https://zjs81.github.io/meshcore-open/app/> runs the new release. Android and
iOS builds are not attached. Re-running the workflow replaces the existing
assets.

