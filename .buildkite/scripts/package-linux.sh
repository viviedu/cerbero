#!/bin/bash
set -euo pipefail

# The bootstrap image's cookbook marks every recipe built, and recipe or patch
# changes COPYed in afterwards evade its mtime-gated change detection. Force a
# rebuild of the recipes this fork patches or configures.
VIVI_PATCHED_RECIPES=(
  gst-plugins-base-1.0
  gst-plugins-bad-1.0
)
./cerbero-uninstalled buildone "${VIVI_PATCHED_RECIPES[@]}"

./cerbero-uninstalled package -t --no-split gstreamer-1.0

mkdir -p artifacts
cp gstreamer-1.0-linux-*.tar.xz artifacts/

# The va plugin and libgstva-1.0 are built without a variant on Linux. Fail
# here if the packages stop shipping them.
contents=$(for f in artifacts/gstreamer-1.0-linux-*.tar.xz; do tar -tf "$f"; done)
for pattern in 'gstreamer-1\.0/libgstva\.so' 'gstreamer-1\.0/libgstva\.a' 'libgstva-1\.0\.so' 'libgstva-1\.0\.a' 'gstreamer-va-1\.0\.pc'; do
  if ! grep -q -E "$pattern" <<<"$contents"; then
    echo "missing from the packages: ${pattern}" >&2
    exit 1
  fi
done
