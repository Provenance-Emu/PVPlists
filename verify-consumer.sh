#!/bin/bash
set -euo pipefail
version=${1:-1.0.0}
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
tmp=$(mktemp -d)
cd "$tmp"
mkdir Sources
cat > Package.swift <<EOF
// swift-tools-version: 6.0
import PackageDescription
let package = Package(
    name: "Probe", platforms: [.macOS(.v14)],
    dependencies: [.package(url: "https://github.com/Provenance-Emu/PVPlists.git", exact: "$version")],
    targets: [.executableTarget(name: "Probe", dependencies: [.product(name: "PVPlists", package: "PVPlists")], path: "Sources")]
)
EOF
cat > Sources/main.swift <<'EOF'
import PVPlists
precondition(CheatCodeTypes(string: "Game Genie") == .gameGenie)
EOF
xcrun swift build --disable-keychain --disable-netrc -j 3
bin=$(xcrun swift build --disable-keychain --disable-netrc --show-bin-path)
otool -L "$bin/Probe" | grep 'PVPlists.framework/'
DYLD_FRAMEWORK_PATH="$bin" "$bin/Probe"
