#!/bin/bash
set -euo pipefail
root=$(pwd)
tmp=$(mktemp -d)
cd "$tmp"
mkdir Sources
cat > Package.swift <<EOF
// swift-tools-version: 6.0
import PackageDescription
let package = Package(
    name: "Probe", platforms: [.macOS(.v14)],
    dependencies: [.package(path: "$root")],
    targets: [.executableTarget(name: "Probe", dependencies: [.product(name: "PVPlists", package: "PVPlists")], path: "Sources")]
)
EOF
cat > Sources/main.swift <<'EOF'
import PVPlists
precondition(CheatCodeTypes(string: "Game Genie") == .gameGenie)
EOF
xcrun swift build -j 3
bin=$(xcrun swift build --show-bin-path)
otool -L "$bin/Probe" | grep 'PVPlists.framework/'
DYLD_FRAMEWORK_PATH="$bin" "$bin/Probe"
