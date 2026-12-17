#!/usr/bin/env bash
set -euo pipefail

# Download ALVR source with its OpenVR submodule.
rm -rf ALVR
git clone --depth 1 --recurse-submodules --shallow-submodules \
  --branch v20.11.1 \
  https://github.com/alvr-org/ALVR.git ALVR

pushd ALVR
test -f openvr/headers/openvr_driver.h
cargo xtask prepare-deps --no-nvidia "$@"
popd

rm -rf cardboard

# Download sdk source
rm -rf cardboard-master download.zip
curl -fLS "https://github.com/googlevr/cardboard/archive/refs/heads/master.zip" -o download.zip
unzip -q download.zip
rm download.zip

# Build sdk
pushd "cardboard-master"
./gradlew sdk:assembleRelease -Parm64-v8a
popd

# Prepare files
mkdir -p cardboard
mv cardboard-master/sdk/build/outputs/aar/sdk-release.aar cardboard/cardboard-sdk.aar
cp cardboard-master/sdk/include/cardboard.h cardboard/cardboard.h
rm -rf cardboard-master
