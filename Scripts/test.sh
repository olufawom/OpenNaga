#!/usr/bin/env bash
set -euo pipefail
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$PROJECT_ROOT/.build"
# The checks cover the model, input, hardware and storage layers, none of which
# touch SwiftUI. `UI/` and `AppDelegate` are excluded so the suite also runs
# with only the Command Line Tools installed: since the macOS 26 SDK, SwiftUI
# declares @State and friends as external macros implemented by the
# SwiftUIMacros plugin, which ships with Xcode and not with the CLT. The UI
# still type-checks in `swift build -c release --product NagaController`, which
# automation runs alongside this script.
SOURCES=()
while IFS= read -r -d '' file; do
  SOURCES+=("$file")
done < <(find "$PROJECT_ROOT/Sources/NagaController" -name '*.swift' \
  ! -name main.swift ! -name AppDelegate.swift ! -path '*/UI/*' -print0)
while IFS= read -r -d '' file; do
  SOURCES+=("$file")
done < <(find "$PROJECT_ROOT/Tests" -name '*.swift' ! -path '*/NagaControllerTests/*' -print0)
printf 'Compiling dependency-free tests with the macOS SDK...\n'
swiftc -swift-version 5 -parse-as-library -module-name NagaController \
  "${SOURCES[@]}" -framework Cocoa -framework IOKit -framework CoreBluetooth \
  -framework UserNotifications -o "$PROJECT_ROOT/.build/NagaControllerTests"
"$PROJECT_ROOT/.build/NagaControllerTests"
