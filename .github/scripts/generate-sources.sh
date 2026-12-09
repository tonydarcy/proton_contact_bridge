#!/usr/bin/env bash
# Generates protobuf, ffigen and build_runner sources (same steps as codemagic.yaml).
set -euxo pipefail

export PATH="$(go env GOPATH)/bin:$HOME/.pub-cache/bin:$PATH"
go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
dart pub global activate protoc_plugin "$PROTOC_DART_VERSION"

flutter pub get

# src/Makefile builds the cgo header with GOOS=ios, which needs Xcode. On other
# hosts, produce the same header from a host build so make sees it as current.
if [[ "$(uname)" != "Darwin" ]]; then
  (cd proton_go_api_bridge/src && CGO_ENABLED=1 go build -buildmode=c-archive -o native.a && rm -f native.a)
fi

(cd proton_go_api_bridge && flutter pub get && make && dart run build_runner build)
dart run build_runner build
