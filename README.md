<p align="center">
  <a href="https://norite.studio/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="docs/brand/norite-lockup-dark.svg">
      <img alt="Norite" src="docs/brand/norite-lockup-light.svg" width="220">
    </picture>
  </a>
</p>

<p align="center">
  <img src="assets/app-icon/brookitephoto.svg" width="128" height="128" alt="BrookitePhoto icon: a bone aperture on a brick badge">
</p>

<h1 align="center">BrookitePhoto</h1>

<p align="center">
  <b>A fast, local, private photo library and RAW developer — part of the Norite Suite.</b><br>
  Import, organise, and develop photographs without changing the originals.<br>
  macOS · Windows · Linux · FreeBSD · Web
</p>

<p align="center">
  <img alt="Written in Rust" src="https://img.shields.io/badge/written%20in-Rust-953223?style=flat-square">
  <img alt="Platforms: macOS, Windows, Linux, FreeBSD, web" src="https://img.shields.io/badge/runs%20on-macOS%20%C2%B7%20Windows%20%C2%B7%20Linux%20%C2%B7%20FreeBSD%20%C2%B7%20web-2A2A2D?style=flat-square">
  <img alt="No account, no telemetry" src="https://img.shields.io/badge/no%20account-no%20telemetry-953223?style=flat-square">
</p>

<p align="center">
  <a href="https://norite.studio/brookitephoto"><b>BrookitePhoto</b></a> ·
  <a href="https://norite.studio/docs/brookitephoto">Documentation</a> ·
  <a href="https://norite.studio/">Norite Suite</a>
</p>

---

## Highlights

- **Non-destructive development**: exposure, colour, detail, and masks, with the original file left untouched.
- **A real library**: import, rate, flag, filter, and gather photographs into albums.
- **Local and private**: runs offline, with no account and no telemetry. Startup update checks are off until you turn them on.
- **Scriptable CLI**: `brookitephoto-cli` renders and runs library commands without opening the window.

BrookitePhoto keeps its own settings. It does not read or write a LightCraft profile.

## Building from source

```sh
# Desktop app (produces target/release/brookitephoto)
cargo build --release -p lightcraft

# Headless CLI (produces target/release/brookitephoto-cli)
cargo build --release -p lightcraft-cli

# Run the desktop app
cargo run -p lightcraft --bin brookitephoto

# Run the CLI
cargo run -p lightcraft-cli --bin brookitephoto-cli -- --help
```

Settings live in `%APPDATA%\BrookitePhoto` on Windows, `~/Library/Application Support/BrookitePhoto` on macOS, and `~/.config/brookitephoto` on Linux. `BROOKITEPHOTO_CONFIG_DIR` overrides that folder. `LIGHTCRAFT_CONFIG_DIR` is not read.

## The Norite Suite

BrookitePhoto is one of seven mineral-named tools in the **Norite** suite:

| Product | Role |
|---|---|
| **BrucitePDF** | PDF editor |
| **WulfeniteCAD** | 2D CAD |
| **BorniteUI** | Interface design |
| **LimonitePaint** | Raster image editor |
| **BrookitePhoto** | Photo library and RAW |
| **Cryolite3D** | Parametric 3D CAD |
| **StibniteVector** | Vector illustration |

## Licensing and attribution

BrookitePhoto is based on LightCraft by the ArtCraft team and contributors, licensed under the MIT License or the Apache License, Version 2.0 (see [LICENSE-MIT](LICENSE-MIT), [LICENSE-APACHE](LICENSE-APACHE), [NOTICE](NOTICE), and [ATTRIBUTION.md](assets/ATTRIBUTION.md)).

The Norite and BrookitePhoto names, wordmarks, marks, and app icons in `docs/brand/` and `assets/app-icon/` are trademarks of Norite and are not open source (see [docs/brand/LICENSE-brand.txt](docs/brand/LICENSE-brand.txt)).

Shared craft-fonts, when a build is given `CRAFT_FONTS_DIR`, are a suite font store. Reading those fonts is not a profile import.
