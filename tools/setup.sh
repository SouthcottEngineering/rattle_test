#!/usr/bin/env bash
# Builds the Rattle compiler from the source that is pinned in third_party/rattle.
#
# Upstream has no prebuilt compiler, and says that this takes four to six hours on 12 cores with
# 32 GiB of memory. It can be silent for an hour. If you interrupt it, the next run starts over.
# Once the compiler exists, this does nothing.
#
# It runs at the lowest CPU priority. Only this step needs Rust, which goes in .tools/ and not in
# your home folder.
#
#   JOBS   How many processes stage 1 runs at once, at up to 4 GiB each. Upstream's script takes all
#          the memory that is free. The default here is 7, its choice for a machine with 32 GiB.

set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

rustup_version=1.29.4
rustup_sha256=dd881cd289f588cae10e098b675fe77e2dc66cba7246a2ef2381f33a0f363c13

upstream=third_party/rattle
compiler=$upstream/rattle/build/rattle

if [ -x "$compiler" ]; then
  echo "The compiler is already built: $compiler"
  exit
fi

if [ "$(uname -sm)" != "Linux x86_64" ] || ! grep -qw avx2 /proc/cpuinfo; then
  echo "error: Rattle only supports x86-64 Linux with AVX2" >&2
  exit 1
fi
for tool in curl gcc git; do
  command -v "$tool" > /dev/null || { echo "error: $tool is not installed" >&2; exit 1; }
done

[ -e "$upstream/rattle/bootstrap.sh" ] || git submodule update --init "$upstream"

export RUSTUP_HOME=$PWD/.tools/rustup CARGO_HOME=$PWD/.tools/cargo
export PATH=$CARGO_HOME/bin:$PATH
if [ ! -x "$CARGO_HOME/bin/rustup" ]; then
  mkdir -p .tools
  curl -fsSL -o .tools/rustup-init \
    "https://static.rust-lang.org/rustup/archive/$rustup_version/x86_64-unknown-linux-gnu/rustup-init"
  echo "$rustup_sha256  .tools/rustup-init" | sha256sum --check --quiet
  chmod 755 .tools/rustup-init
  .tools/rustup-init -y --no-modify-path --profile minimal --default-toolchain none
  rm .tools/rustup-init
fi

# In this folder, rustup uses the nightly compiler that upstream's rust-toolchain.toml names.
(cd "$upstream/antt" && rustup toolchain install && rustup target add x86_64-unknown-linux-musl)

echo "Building the compiler. This takes hours."
JOBS=${JOBS:-7} nice -n 19 "$upstream/rattle/bootstrap.sh"
