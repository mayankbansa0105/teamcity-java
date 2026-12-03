#!/usr/bin/env bash
# Simple CI pipeline:
#   check JDK -> compile main -> compile tests -> test -> package (artifact) -> docker build -> optional push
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
JAR_NAME="teamcity-java-1.0.0.jar"

echo "==> [1/6] Checking Java version"
java -version 2>&1 | head -1
java -version 2>&1 | grep -q 'version "21' || { echo "JDK 21 required"; exit 1; }

echo "==> [2/6] Clean and compile main sources"
mvn -B -q clean compile
test -f target/classes/com/example/App.class || { echo "Main compile produced no classes"; exit 1; }
echo "Compiled: target/classes/com/example/App.class"

echo "==> [3/6] Compile test sources"
mvn -B -q test-compile
test -f target/test-classes/com/example/AppTest.class || { echo "Test compile produced no classes"; exit 1; }
echo "Compiled: target/test-classes/com/example/AppTest.class"

echo "==> [4/6] Test"
mvn -B test

echo "==> [5/6] Package and publish artifact"
mvn -B -q package -DskipTests
mkdir -p "$ARTIFACT_DIR"
cp "target/$JAR_NAME" "$ARTIFACT_DIR/"
echo "Artifact: $ARTIFACT_DIR/$JAR_NAME"

echo "==> [6/6] Docker build"
docker build -t "$IMAGE_NAME:$IMAGE_TAG" -t "$IMAGE_NAME:latest" .
if [[ "${PUSH_IMAGE:-0}" == "1" ]]; then
  docker push "$IMAGE_NAME:$IMAGE_TAG"
  docker push "$IMAGE_NAME:latest"
fi

echo "Pipeline finished OK"
