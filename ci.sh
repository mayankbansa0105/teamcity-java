#!/usr/bin/env bash
# Simple CI pipeline: build -> test -> package (artifact) -> docker build -> optional push.
# Usage: ./ci.sh
# Optional env vars:
#   JAVA_HOME     JDK 21 location (default: Homebrew openjdk@21 on macOS)
#   IMAGE_NAME    Docker image name (default: teamcity-java)
#   IMAGE_TAG     Docker tag (default: short git SHA or "local")
#   PUSH_IMAGE=1  push the docker image to the registry in IMAGE_NAME
set -euo pipefail

export JAVA_HOME="${JAVA_HOME:-/opt/homebrew/opt/openjdk@21}"
export PATH="$JAVA_HOME/bin:$PATH"

IMAGE_NAME="${IMAGE_NAME:-teamcity-java}"
IMAGE_TAG="${IMAGE_TAG:-$(git rev-parse --short HEAD 2>/dev/null || echo local)}"
ARTIFACT_DIR="dist"

echo "==> [1/5] Checking Java version"
java -version 2>&1 | head -1
java -version 2>&1 | grep -q 'version "21' || { echo "JDK 21 required"; exit 1; }

echo "==> [2/5] Build"
mvn -B -q clean compile

echo "==> [3/5] Test"
mvn -B test

echo "==> [4/5] Package and publish artifact"
mvn -B -q package -DskipTests
mkdir -p "$ARTIFACT_DIR"
cp target/teamcity-java-1.0.0.jar "$ARTIFACT_DIR/"
echo "Artifact: $ARTIFACT_DIR/teamcity-java-1.0.0.jar"

echo "==> [5/5] Docker build"
docker build -t "$IMAGE_NAME:$IMAGE_TAG" -t "$IMAGE_NAME:latest" .
if [[ "${PUSH_IMAGE:-0}" == "1" ]]; then
  docker push "$IMAGE_NAME:$IMAGE_TAG"
  docker push "$IMAGE_NAME:latest"
fi

echo "Pipeline finished OK"
