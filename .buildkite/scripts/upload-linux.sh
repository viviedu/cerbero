#!/bin/bash
set -euo pipefail

BUCKET="vivi-devops-packages"

# Ensure S3 calls resolve to the bucket's region regardless of agent config.
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-${BUILDKITE_S3_DEFAULT_REGION:-ap-southeast-2}}"

# Slashes in the branch name become dashes so the key stays one level deep.
branch="${BUILDKITE_BRANCH//\//-}"
dest="s3://${BUCKET}/gstreamer/gstreamer-1.0-${branch}-g${BUILDKITE_COMMIT:0:8}.tar.xz"

echo "--- :buildkite: Download the package"
mkdir -p artifacts
buildkite-agent artifact download 'artifacts/gstreamer-1.0-linux-*.tar.xz' .

shopt -s nullglob
packages=(artifacts/gstreamer-1.0-linux-*.tar.xz)
if [ "${#packages[@]}" -ne 1 ]; then
  echo "expected one package, found ${#packages[@]}: ${packages[*]}" >&2
  exit 1
fi

echo "--- :s3: Upload to ${dest}"
aws s3 cp --no-progress --acl public-read "${packages[0]}" "${dest}"
