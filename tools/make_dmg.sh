#!/bin/sh
# Make the macOS disk image: tools/make_dmg.sh <build dir> <output .dmg> <volume name>
#
# The disk image contains:
#   Mirage.app                the standalone app
#   Applications              a link to /Applications (drag Mirage.app onto it)
#   Plug-Ins/                 Mirage.component, Mirage.vst3 and Mirage.clap
#   README.md, LICENSE.md, THIRD_PARTY_NOTICES.md
set -e
BUILD=$1; OUT=$2; VOLNAME=${3:-Mirage}
case $OUT in /*) ;; *) OUT="$PWD/$OUT" ;; esac
ROOT=$(cd "$(dirname "$0")/.." && pwd)
STAGE=$(mktemp -d)/$VOLNAME
mkdir -p "$STAGE/Plug-Ins"
for b in Mirage.app Mirage.component Mirage.vst3 Mirage.clap; do
    case $b in Mirage.app) DEST="$STAGE" ;; *) DEST="$STAGE/Plug-Ins" ;; esac
    cp -R "$BUILD/bin/$b" "$DEST/"
    # Ad-hoc signature (not a Developer ID: remove the quarantine flag after the copy, see README).
    codesign --force --deep --sign - --timestamp=none "$DEST/$b"
    codesign --verify --strict "$DEST/$b"
done
ln -s /Applications "$STAGE/Applications"
cp "$ROOT/README.md" "$ROOT/LICENSE.md" "$ROOT/THIRD_PARTY_NOTICES.md" "$STAGE/"
rm -f "$OUT"
# hdiutil sometimes fails with "Resource busy" on CI runners: try again a few times.
for i in 1 2 3 4 5; do
    if hdiutil create -volname "$VOLNAME" -srcfolder "$STAGE" -ov -format UDZO -fs HFS+ "$OUT"; then
        break
    fi
    [ "$i" = 5 ] && exit 1
    sleep 5
done
hdiutil verify "$OUT"
echo "wrote $OUT"
