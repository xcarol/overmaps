#!/bin/bash
# Safe Gradle daemon and Kotlin DSL cache cleaner for Overmaps.

set -e

if [ -x "android/gradlew" ]; then
  echo "Stopping Gradle daemons..."
  (cd android && ./gradlew --stop) || true
fi

PIDS=$(ps aux | grep '[G]radleDaemon' | grep -v 'clean-gradle.sh' | awk '{print $2}' || true)
if [ -n "$PIDS" ]; then
  echo "Killing leftover Gradle daemon processes: $PIDS"
  kill -9 $PIDS || true
else
  echo "No leftover Gradle daemon processes found."
fi

echo "Cleaning Kotlin DSL caches and project-local android/.gradle..."
rm -rf ~/.gradle/caches/*/kotlin-dsl
rm -rf android/.gradle

echo "Rebuilding debug APK with refreshed dependencies..."
(cd android && ./gradlew assembleDebug --refresh-dependencies)
