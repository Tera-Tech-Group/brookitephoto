# Releasing BrookitePhoto

The release pipeline is [`.github/workflows/release.yml`](../.github/workflows/release.yml).
It runs on every push to the `release` branch. A maintainer can also dispatch it manually, with
an optional version override such as `1.2.0-rc.1`; the release environment's branch restrictions
still apply.

## Prepare and start a release

1. Merge the release-ready changes into `release`.
2. Set the workspace version in `Cargo.toml` (for example, with `cargo xtask version set 1.2.0`).
   For a manual workflow run, the version input can override the workspace version for that run.
   Use a semantic version such as `1.2.0` or `1.2.0-rc.1`; versions containing a hyphen are
   marked as prereleases.
3. Push to `release`, or dispatch the workflow on `release` with dry-run left off. A dispatch on another
   branch, or a dispatch with dry-run set, builds unsigned packages and does not publish a draft.
4. Check the workflow run and its artifacts. On success, the workflow creates or updates a **draft**
   GitHub Release named `BrookitePhoto v<version>`, targeted at the commit that triggered the run.
   Review the draft and its `SHA256SUMS.txt`, then publish it in GitHub Releases when ready.

The workflow replaces assets when it updates an existing draft. It stops rather than overwriting a
release that has already been published, so bump the version before producing another release.

## Builds and artifacts

Release jobs build macOS universal, Windows x64/ARM64, Linux x86_64/aarch64/riscv64, FreeBSD x86_64/aarch64,
and the WASM web app. The platform scripts in [`packaging/`](../packaging/) write their outputs to
`dist/release/` (the full list of files is the README's Downloads section):

- macOS: app DMG and CLI ZIP.
- Windows: MSI installer and portable ZIP for each architecture.
- Linux: AppImage (with its `.AppImage.zsync`), `.deb`, `.rpm`, and `.tar.gz` for each
  architecture (`packaging/linux/package.sh`). Each AppImage embeds
  `gh-releases-zsync|storytold|lightcraft|latest|lightcraft-*-linux-<arch>.AppImage.zsync`, so
  AppImageUpdate fetches only the changed blocks from the latest published (non-pre-) release.
- Linux riscv64: `.deb`, `.rpm`, and `.tar.gz`, cross-compiled on Ubuntu 24.04 against its riscv64 ports
  libraries (so glibc 2.39 or newer), with the CLI smoke-tested under QEMU (`CROSS_*` variables
  of `packaging/linux/package.sh`).
- Flatpak: a single-file `.flatpak` bundle for each architecture, repackaged from that
  architecture's Linux tarball (`packaging/linux/flatpak-bundle.sh` with
  `packaging/linux/flatpak/studio.norite.brookitephoto.bundle.yml`; no Rust build). The from-source
  manifest `studio.norite.brookitephoto.yml` is for Flathub; packaging-lint keeps their runtime and
  `finish-args` identical.
- FreeBSD: `brookitephoto-<version>-freebsd-<arch>.tar.gz` (x86_64 or aarch64), a `/usr/local`-style tree
  built for the shared FreeBSD 15.1-STABLE release target (`packaging/freebsd/package.sh`). Install
  with `tar -xzf <file> --strip-components 1 -C /usr/local`.
- Web: `lightcraft-web-<version>.zip`.

Signed jobs use the `release` environment: Windows, macOS, Linux, and the draft release. A dry run
does not select that environment, so it has no signing secrets. Dispatching the workflow on a
branch other than `release` (`gh workflow run release.yml --ref <branch>`) is a dry run.

Windows x64 runs on `windows-latest` and Windows ARM64 on `windows-11-arm`. macOS universal runs
on `macos-15`. Linux x86_64 runs on `ubuntu-22.04` and Linux aarch64 on `ubuntu-22.04-arm`.

The Linux builds run on Ubuntu 22.04 and target glibc 2.35 or newer. AppImages and binaries may
also require system libraries for the windowing stack; the `.deb` and `.rpm` packages declare
their runtime dependencies.

Release builds fetch the pinned [`storytold/craft-fonts`](https://github.com/storytold/craft-fonts)
revision and require it (`CRAFT_FONTS_REQUIRED=1`). Keep that pin deliberate when updating the
workflows, and bump it (in `release.yml`, `ci.yml`, `ci-windows.yml`, `freebsd.yml`,
`nightly-macos.yml`, `packaging/fonts.sh`, and `packaging/windows/fonts.ps1`) whenever craft-fonts adds a face a
shipped language needs: a stale pin still builds, it just ships tofu (issue #319: v0.4.0 pinned a revision
from before Noto Sans CJK SC, so Simplified Chinese had no glyphs). Before a release, check the pin against
craft-fonts' `fonts/manifest.txt` and run `CRAFT_FONTS_DIR=../craft-fonts cargo test -p lightcraft-ui-egui i18n`,
whose glyph-coverage test checks the characters in available faces. `CRAFT_FONTS_REQUIRED=1` now also makes
the native build fail if the pinned manifest lacks Noto Sans CJK SC Regular (`Hans`), BIZ UDPGothic Regular,
Noto Sans Thai Regular (`Thai`) or Noto Sans Hebrew Regular (`Hebr`); the web build requires all but the
Chinese face and packages Noto Sans CJK SC as a separate asset.

Local macOS, Linux and Windows packaging scripts automatically use the sibling `../craft-fonts`
checkout. If it is absent, they clone it at revision
`b076417b5880bd4154bd22f00695b1d28c6bea83` (keep the pins in `packaging/fonts.sh` and
`packaging/windows/fonts.ps1` in sync with the release workflow). Existing checkouts are left untouched.
Set `CRAFT_FONTS_DIR` to use another
checkout; relative paths resolve from the workspace root. The script requires the Chinese and Japanese
UI faces and includes their OFL licences in the package. Download failures or incomplete checkouts
stop packaging with an error. `--skip-build` (`-SkipBuild` on Windows) packages existing binaries without downloading fonts or
changing what they embed; pass the same `CRAFT_FONTS_DIR` used to compile them so their licences ship.

## Signing credentials

All credentials are stored as secrets in the GitHub `release` environment. A push to `release`
requires them. A dry run leaves the artifacts unsigned.

- **macOS signing:** `APPLE_CERTIFICATE`, `APPLE_CERTIFICATE_PASSWORD`, and `KEYCHAIN_PASSWORD`.
  **Notarization** needs all of `APPLE_ID`, `APPLE_PASSWORD` (an app-specific password), and
  `APPLE_TEAM_ID`. A signed release requires the full set.
- **Windows signing:** either `WINDOWS_CERTIFICATE` and `WINDOWS_CERTIFICATE_PASSWORD`, or Azure
  Trusted Signing credentials: `AZURE_TENANT_ID`, `AZURE_CLIENT_ID`, `AZURE_CLIENT_SECRET`,
  `AZURE_SIGNING_ENDPOINT`, `AZURE_SIGNING_ACCOUNT`, and `AZURE_CERT_PROFILE`.
- **Linux signing:** `LINUX_SIGNING_KEY`, an ASCII-armored OpenPGP secret key with no passphrase.
  It signs the RPM packages and `SHA256SUMS.txt`. The web zip is not code-signed.

The release job computes SHA-256 checksums for the complete artifact set, signs that file with
`LINUX_SIGNING_KEY`, and attaches both to the draft release.

## Flatpak

The release workflow builds a `.flatpak` bundle for each Linux architecture from that
architecture's tarball (`packaging/linux/flatpak-bundle.sh`). It does not push an OCI image.
