#!/usr/bin/env bash
# Validate the staged Arch launcher without building or opening BrookitePhoto.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
stage="$work/source"
dst="$work/dist"
base=lightcraft-0.0.1-nightly.1-linux-x86_64
mkdir -p "$stage/bin" "$dst" "$work/extract"

# A local argv/env recorder stands in for the compiled binaries. It never opens a UI.
cat >"$stage/bin/brookitephoto" <<'RECORDER'
#!/bin/sh
printf 'CONFIG=<%s>\n' "${BROOKITEPHOTO_CONFIG_DIR-<unset>}"
printf 'LIBRARY=<%s>\n' "${BROOKITEPHOTO_LIBRARY-<unset>}"
for arg in "$@"; do
  printf '<%s>\n' "$arg"
done
RECORDER
chmod 755 "$stage/bin/brookitephoto"
cp "$stage/bin/brookitephoto" "$stage/bin/brookitephoto-cli"
# A minimal FHS share tree, so the Nightly desktop/metainfo/icon rewrite is exercised.
mkdir -p "$stage/share/applications" "$stage/share/metainfo" "$stage/share/icons/hicolor/256x256/apps"
cat >"$stage/share/applications/studio.norite.brookitephoto.desktop" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=BrookitePhoto
Exec=brookitephoto %F
Icon=studio.norite.brookitephoto
StartupWMClass=studio.norite.brookitephoto
MimeType=image/jpeg;
DESKTOP
cat >"$stage/share/metainfo/studio.norite.brookitephoto.metainfo.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<component type="desktop-application">
  <id>studio.norite.brookitephoto</id>
  <name>BrookitePhoto</name>
  <launchable type="desktop-id">studio.norite.brookitephoto.desktop</launchable>
  <icon type="stock">studio.norite.brookitephoto</icon>
  <provides><binary>lightcraft</binary></provides>
</component>
XML
: >"$stage/share/icons/hicolor/256x256/apps/studio.norite.brookitephoto.png"

bash "$HERE/nightly-arch-tar.sh" "$stage" "$work/stage" "$dst" "$base"
tar -xzf "$dst/$base.tar.gz" -C "$work/extract"
bin="$work/extract/$base/bin"
# Simulate the existing Arch bin-tree copy and public launcher rename.
mkdir -p "$work/installed"
cp -R "$bin" "$work/installed/bin"
bin="$work/installed/bin"
mv "$bin/brookitephoto" "$bin/brookitephoto-nightly"
mv "$bin/brookitephoto-cli" "$bin/brookitephoto-nightly-cli"

# Canonical studio.norite.brookitephoto IDs stay intact so arch-package.sh performs the single
# nightly rename cleanly, while the hicolor icon payload is swapped to the Nightly badge icon.
app_id=studio.norite.brookitephoto
share="$work/extract/$base/share"
[[ -f "$share/applications/$app_id.desktop" ]]
[[ ! -e "$share/applications/$app_id.nightly-v1.desktop" ]]
[[ -f "$share/metainfo/$app_id.metainfo.xml" ]]
[[ ! -e "$share/metainfo/$app_id.nightly-v1.metainfo.xml" ]]
[[ -f "$share/icons/hicolor/256x256/apps/$app_id.png" ]]
cmp "$HERE/../../assets/app-icon/brookitephoto-nightly.png" "$share/icons/hicolor/256x256/apps/$app_id.png"

[[ ! -e "$stage/bin/.brookitephoto-nightly" ]]
cmp "$stage/bin/brookitephoto" "$bin/.brookitephoto-nightly/lightcraft"
cmp "$stage/bin/brookitephoto-cli" "$bin/.brookitephoto-nightly/brookitephoto-cli"
export HOME="$work/home with space"
unset XDG_DATA_HOME BROOKITEPHOTO_CONFIG_DIR BROOKITEPHOTO_LIBRARY
expect() {
  expected="$1"
  shift
  actual="$(PATH="$bin:$PATH" brookitephoto-nightly "$@")"
  if [[ "$actual" != "$expected" ]]; then
    printf 'expected:\n%s\nactual:\n%s\n' "$expected" "$actual" >&2
    exit 1
  fi
}
# The GUI starts through the Nightly launch profile: one folder decision, made by the launcher.
profile="$HOME/.local/share/brookitephoto-nightly"
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n<photo with spaces.dng>\n<--other-name.dng>\n' "$profile")" \
  'photo with spaces.dng' '--other-name.dng'
export XDG_DATA_HOME="$work/xdg with space"
profile="$XDG_DATA_HOME/brookitephoto-nightly"
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n<sample.dng>\n' "$profile")" sample.dng
# A bare query is answered by the binary as usual, with no profile tokens and no env written.
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<--version>\n')" --version
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<-V>\n')" -V
# The Launcher's own form arrives already shaped: its profile root wins and nothing is added.
expect "$(printf 'CONFIG=<<unset>>\nLIBRARY=<<unset>>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n</launcher/profiles/brookitephoto>\n<--version>\n')" \
  --launch-profile nightly-v1 --profile-root /launcher/profiles/brookitephoto --version
# An inherited stable variable is passed through untouched (the nightly build refuses it), never
# silently reinterpreted as the profile.
BROOKITEPHOTO_CONFIG_DIR="$work/explicit with space" expect \
  "$(printf 'CONFIG=<%s>\nLIBRARY=<<unset>>\n<--launch-profile>\n<nightly-v1>\n<--profile-root>\n<%s>\n<-->\n<sample.dng>\n' "$work/explicit with space" "$profile")" sample.dng

# The headless CLI takes the same profile through its two host variables.
cli_actual=$(PATH="$bin:$PATH" brookitephoto-nightly-cli calibrate)
cli_expected=$(printf 'CONFIG=<%s>\nLIBRARY=<%s>\n<calibrate>\n' "$profile/Settings" "$profile/Library")
if [[ "$cli_actual" != "$cli_expected" ]]; then
  printf 'expected:\n%s\nactual:\n%s\n' "$cli_expected" "$cli_actual" >&2
  exit 1
fi
cli_actual=$(BROOKITEPHOTO_CONFIG_DIR="$work/cli settings" BROOKITEPHOTO_LIBRARY="$work/cli library" PATH="$bin:$PATH" brookitephoto-nightly-cli calibrate)
cli_expected=$(printf 'CONFIG=<%s>\nLIBRARY=<%s>\n<calibrate>\n' "$work/cli settings" "$work/cli library")
if [[ "$cli_actual" != "$cli_expected" ]]; then
  printf 'expected:\n%s\nactual:\n%s\n' "$cli_expected" "$cli_actual" >&2
  exit 1
fi

echo "PASS: Arch Nightly handoff isolates the profile and preserves launch arguments"
