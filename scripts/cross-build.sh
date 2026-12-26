#!/bin/sh
# Cross-build each GoReleaser target for cmd-proxyd.
# The flake check runs the same loop in CI.
# Run it by hand before a release tag too.
set -eu
for os in linux darwin; do
	for arch in amd64 arm64; do
		echo "build $os/$arch cmd-proxyd"
		CGO_ENABLED=0 GOOS="$os" GOARCH="$arch" \
			go build -buildvcs=false -o /dev/null ./cmd/cmd-proxyd
	done
done
echo "all cross-build targets pass"
