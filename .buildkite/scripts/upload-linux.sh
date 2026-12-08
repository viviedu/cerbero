#!/bin/bash
set -euo pipefail

BUCKET="vivi-devops-packages"

# Ensure S3 calls resolve to the bucket's region regardless of agent config.
export AWS_DEFAULT_REGION="${AWS_DEFAULT_REGION:-${BUILDKITE_S3_DEFAULT_REGION:-ap-southeast-2}}"

# Slashes in the branch name become dashes so the folder stays one level deep.
branch="${BUILDKITE_BRANCH//\//-}"
dest="s3://${BUCKET}/gstreamer/gstreamer-1.0-${branch}-g${BUILDKITE_COMMIT:0:8}/"

echo "--- :buildkite: Download the packages"
mkdir -p artifacts
buildkite-agent artifact download 'artifacts/gstreamer-1.0-linux-*.tar.xz' .

echo "--- :s3: Upload to ${dest}"
for f in artifacts/gstreamer-1.0-linux-*.tar.xz; do
  aws s3 cp --no-progress --acl public-read "$f" "${dest}"
done
