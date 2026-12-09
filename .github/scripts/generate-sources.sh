#!/usr/bin/env bash
# Generates protobuf, ffigen and build_runner sources (same steps as codemagic.yaml).
set -euxo pipefail

export PATH="$(go env GOPATH)/bin:$HOME/.pub-cache/bin:$PATH"
go install google.golang.org/protobuf/cmd/protoc-gen-go@latest
dart pub global activate protoc_plugin "$PROTOC_DART_VERSION"

flutter pub get
(cd proton_go_api_bridge && flutter pub get && make && dart run build_runner build)
dart run build_runner build
