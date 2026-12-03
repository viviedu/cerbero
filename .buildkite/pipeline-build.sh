#!/bin/bash
set -euo pipefail

bootstrap=$(buildkite-agent meta-data get "bootstrap" --default "false")

cat <<EOF
env:
  BUILDKITE_ARTIFACT_UPLOAD_DESTINATION: s3://vivi-buildkite-artifacts/${BUILDKITE_BUILD_ID}
  BUILDKITE_S3_DEFAULT_REGION: ap-southeast-2

steps:
  - label: ":linux: Linux bootstrap"
    key: bootstrap
    if: "'${bootstrap}' == 'true'"
    agents:
      queue: thicc
    plugins:
      - docker-compose#v5.17.0:
          config: .buildkite/docker-compose.buildkite.yml
          build: linux-bootstrap
          cache-from: linux-bootstrap:${GLOBAL_DOCKER_REGISTRY}/build-cache:${BUILDKITE_PIPELINE_SLUG}-linux-bootstrap
          push: linux-bootstrap:${GLOBAL_DOCKER_REGISTRY}/build-cache:${BUILDKITE_PIPELINE_SLUG}-linux-bootstrap

  - label: ":linux: Linux package"
    key: package
    depends_on: bootstrap
    agents:
      queue: thicc
    command: .buildkite/scripts/package-linux.sh
    plugins:
      - docker-compose#v5.17.0:
          config: .buildkite/docker-compose.buildkite.yml
          build: linux-package
          args:
            - GLOBAL_DOCKER_REGISTRY
            - BUILDKITE_PIPELINE_SLUG
          cache-from: linux-package:${GLOBAL_DOCKER_REGISTRY}/build-cache:${BUILDKITE_PIPELINE_SLUG}-linux-package
          push: linux-package:${GLOBAL_DOCKER_REGISTRY}/build-cache:${BUILDKITE_PIPELINE_SLUG}-linux-package
          run: linux-package
          volumes:
            - ./artifacts:/workspace/artifacts
      - artifacts#v1.11.0:
          upload:
            - artifacts/gstreamer-1.0-linux-*.tar.xz
EOF
