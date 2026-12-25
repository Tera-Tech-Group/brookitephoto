#!/usr/bin/env bash
# Stage the BrookitePhoto Nightly-only handoff for the Arch packager.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"
source_tree="$1"
work="$2"
destination="$3"
basename="$4"
stage="$work/$basename"

mkdir -p "$work"
cp -R "$source_tree" "$stage"
mkdir "$stage/bin/.brookitephoto-nightly"
mv "$stage/bin/brookitephoto" "$stage/bin/.brookitephoto-nightly/lightcraft"
mv "$stage/bin/brookitephoto-cli" "$stage/bin/.brookitephoto-nightly/brookitephoto-cli"
cp "$here/nightly-arch-launch.sh" "$stage/bin/brookitephoto"
cp "$here/nightly-arch-launch.sh" "$stage/bin/brookitephoto-cli"
chmod 755 "$stage/bin/brookitephoto" "$stage/bin/brookitephoto-cli"

# Leave share/ at the canonical studio.norite.brookitephoto IDs so arch-package.sh derives
# studio.norite.brookitephoto.nightly and performs the nightly renames cleanly without double-suffixing.
# Swap the hicolor icon content to the Nightly badge under the canonical name so arch-package.sh
# renames it to studio.norite.brookitephoto.nightly.png.
app_id=studio.norite.brookitephoto
if [[ -d "$stage/share/icons/hicolor" ]]; then
  nightly_icon="$here/../../assets/app-icon/brookitephoto-nightly.png"
  if [[ -f "$nightly_icon" ]]; then
    rm -rf "$stage/share/icons/hicolor"
    install -Dm644 "$nightly_icon" "$stage/share/icons/hicolor/256x256/apps/$app_id.png"
  fi
fi
tar -C "$work" -czf "$destination/$basename.tar.gz" "$basename"
echo "wrote $destination/$basename.tar.gz"
