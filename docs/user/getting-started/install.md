---
title: Install BrookitePhoto
description: Download BrookitePhoto for Windows 11, macOS or Linux, install it, and open your photo library.
order: 10
verified: 0.7.1
---

Download the file for your system from the [latest release](https://norite.studio/brookitephoto) and install it. In the file names, `<version>` stands for the version number, for example `0.7.1`. The [BrookitePhoto page](https://norite.studio/brookitephoto) also links the download.

## Windows 11

1. Open the [latest release](https://norite.studio/brookitephoto).
2. Download `brookitephoto-<version>-windows-x64.msi`. It fits most PCs (Intel and AMD, 64-bit).
3. Run the file. The first page asks who to install BrookitePhoto for. **Only for me** is the default: it needs no administrator permission and installs to `%LOCALAPPDATA%\Programs\Norite\BrookitePhoto`. **Everyone on this computer** asks for an administrator and installs to `C:\Program Files\Norite\BrookitePhoto` (`Program Files (x86)` for the 32-bit build). Upgrades stay in the folder you chose.
4. At the end, choose the option to start BrookitePhoto.

For a Snapdragon or other Arm PC, download `brookitephoto-<version>-windows-arm64.msi` instead. For a 32-bit Windows, download `brookitephoto-<version>-windows-x86.msi`.

Upgrading from an installer older than 0.6.0 also keeps BrookitePhoto in the folder it was installed in. An upgrade uses the folder that the earlier install recorded and does not check that it still exists, so if you deleted that folder, the upgrade creates it again.

To run it without installing, download `brookitephoto-<version>-windows-x64-portable.zip`. Portable builds for `arm64` and `x86` are on the release page too.

## macOS

1. Download `brookitephoto-<version>-macos-universal.dmg`. It works on Apple silicon and Intel Macs, and is signed and notarized.
2. Open the file and install BrookitePhoto.

## Linux

The release has these files for `x86_64` and `aarch64` (Arm). Replace `x86_64` with `aarch64` on Arm.

| File                                         | Notes                                                    |
|----------------------------------------------|----------------------------------------------------------|
| `brookitephoto-<version>-linux-x86_64.AppImage` | Runs anywhere.                                           |
| `brookitephoto-<version>-linux-x86_64.flatpak`  | Sandboxed. Install with `flatpak install --user <file>`. |
| `brookitephoto-<version>-linux-x86_64.deb`      | For Debian and Ubuntu.                                   |
| `brookitephoto-<version>-linux-x86_64.rpm`      | For Fedora, RHEL and openSUSE.                           |
| `brookitephoto-<version>-linux-x86_64.tar.gz`   | Unpack anywhere.                                         |

RISC-V builds are on the release page too. On a Wayland desktop, BrookitePhoto runs through XWayland when it is available, because only X11 gives it file drag-and-drop.

## FreeBSD

Release packaging note (v0.22.0): the release includes FreeBSD tarballs for x86_64 and aarch64 (ARM64). Current prebuilt FreeBSD binaries require FreeBSD 15.1 or later. This note reflects the release assets and build target; the rest of this guide retains its earlier verification version.

## Install with ArtCraft Launcher

[ArtCraft Launcher](https://norite.studio/docs/craft-launcher) lists BrookitePhoto and can install and update it for you. On Windows it installs the release `.msi`.

## In a web browser

The release also has `lightcraft-web-<version>.zip`, a static site that runs BrookitePhoto in a modern browser. Host it on any static web server.

## First run

1. Start BrookitePhoto. It opens your library at `~/Pictures/BrookitePhoto Library`. A new library starts with demo photos.
2. To bring in your own photos, see [Import photos](../guides/import-photos.md).

## Still stuck?

Ask in [Discord](https://norite.studio) or open an issue in the [issue tracker](https://github.com/Tera-Tech-Group/brookitephoto/issues).
