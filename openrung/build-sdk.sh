#!/bin/sh
# SPDX-License-Identifier: MPL-2.0
set -eu
cd "$(dirname "$0")"
sdk=${OPENRUNG_SDK:-../../openrung-sdk}
rev=a0ce31991333f5e84f91ae4906f06506cb5a0dd5
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git -C "$sdk" archive "$rev" > "$work/source.tar"
tar -xf "$work/source.tar" -C "$work"

# Compile the patched package inside the temporary binding module. Keep xrayrt
# and all module pins intact, and never write to the SDK checkout or Go cache.
module=github.com/openrung/openrung/sdkcore
core=$(cd "$work/binding" && go mod download "$module" && go list -m -f '{{.Dir}}' "$module")
dest="$work/binding/internal/sdkcore"
mkdir -p "$dest"
cp "$core"/*.go "$core/VERSION" "$core/LICENSE" telegram*.go "$dest/"
chmod u+w "$dest/hosts.go"
(cd "$dest" && patch hosts.go) < hosts.patch
(
    cd "$work/binding"
    sed -i '' "s|\"$module\"|\"$(go list -m)/internal/sdkcore\"|" binding.go
    gofmt -w binding.go
    test -z "$(gofmt -l .)"
    go vet ./...
    go test -race ./...
)
sh "$work/scripts/license-gate.sh" source
sh "$work/scripts/build-ios.sh"
sh "$work/scripts/license-gate.sh" built
if [ "${1:-}" = test ]; then
    (cd "$work" && xcodebuild test -scheme OpenRung -parallel-testing-enabled NO -collect-test-diagnostics never \
        -destination "${DESTINATION:-platform=iOS Simulator,name=iPhone 17 Pro,OS=26.5}")
fi
mkdir -p sdk
rm -rf sdk/OpenRungCore.xcframework sdk/Sources
cp -R "$work/ios/OpenRungCore.xcframework" "$work/ios/Sources" "$work/THIRD_PARTY_NOTICES.md" sdk/
