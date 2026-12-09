#!/bin/sh
set -eu

pacman -Sy --noconfirm curl wget git base-devel

curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile default

if [ -f "$HOME/.cargo/env" ]; then
  . "$HOME/.cargo/env"
fi
export PATH="$HOME/.cargo/bin:$PATH"

cargo --version
rustc --version

git clone https://github.com/QaidVoid/glycin-ng.git
cd glycin-ng/src/
cargo build --release -p glycin-ng-c
cargo build --release -p glycin-ng-libglycin-shim
cd ..

mkdir -p "${GITHUB_WORKSPACE:-/work}/glycin-libs"
install -D -m 755 ./target/release/libglycin_ng.so "${GITHUB_WORKSPACE:-/work}/glycin-libs/libglycin_ng.so"
install -D -m 755 ./target/release/libglycin_2.so "${GITHUB_WORKSPACE:-/work}/glycin-libs/libglycin-2.so.0"
install -D -m 644 ./include/glycin_ng.h "${GITHUB_WORKSPACE:-/work}/glycin-libs/include/glycin-ng/glycin_ng.h"
install -D -m 644 ./glycin-2-header "${GITHUB_WORKSPACE:-/work}/glycin-libs/include/glycin-2/glycin.h"#!/bin/sh
pacman -Sy --noconfirm curl wget git
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
git clone https://github.com/QaidVoid/glycin-ng.git
cd glycin-ng/src/
cargo build --release -p glycin-ng-c
cargo build --release -p glycin-ng-libglycin-shim
cd ..
mkdir ${GITHUB_WORKSPACE}/glycin-libs
install -D -m 755 ./target/release/libglycin_ng.so ${GITHUB_WORKSPACE}/glycin-libs/libglycin_ng.so
install -D -m 755 ./target/release/libglycin_2.so ${GITHUB_WORKSPACE}/glycin-libs/libglycin-2.so.0
install -D -m 644 ./include/glycin_ng.h ${GITHUB_WORKSPACE}/glycin-libs/include/glycin-ng/glycin_ng.h
install -D -m 644 ./glycin-2-header ${GITHUB_WORKSPACE}/glycin-libs/include/glycin-2/glycin.h
