#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
RUST_LIB_DIR="${XDG_DATA_HOME:-$HOME/.local/lib}/daemonos-rust"
REPO="aarushdalal/daemon-flow"
TAG="v0.5.0"

mkdir -p "$BIN_DIR" "$RUST_LIB_DIR"

installed=0
if command -v cargo >/dev/null 2>&1 && [[ -f "$SCRIPT_DIR/rust/Cargo.toml" ]]; then
  echo "Building omarchy-flow native binary with Cargo..."
  if cargo build --release --manifest-path "$SCRIPT_DIR/rust/Cargo.toml" -p omarchy-flow; then
    install -m 0755 "$SCRIPT_DIR/rust/target/release/omarchy-flow" "$RUST_LIB_DIR/omarchy-flow"
    cat > "$BIN_DIR/omarchy-flow" <<EOF
#!/bin/sh
exec "\${XDG_DATA_HOME:-\$HOME/.local/lib}/daemonos-rust/omarchy-flow" "\$@"
EOF
    chmod +x "$BIN_DIR/omarchy-flow"
    installed=1
  fi
fi

if (( ! installed )) && [[ "$(uname -m)" == "x86_64" ]]; then
  tmpdir="$(mktemp -d)"
  trap 'rm -rf "$tmpdir"' EXIT
  url="https://github.com/${REPO}/releases/download/${TAG}/omarchy-flow-linux-x86_64.tar.gz"
  if command -v curl >/dev/null 2>&1 && curl -fsSL "$url" -o "$tmpdir/flow.tar.gz"; then
    tar -xzf "$tmpdir/flow.tar.gz" -C "$RUST_LIB_DIR"
    chmod +x "$RUST_LIB_DIR/omarchy-flow"
    cat > "$BIN_DIR/omarchy-flow" <<EOF
#!/bin/sh
exec "\${XDG_DATA_HOME:-\$HOME/.local/lib}/daemonos-rust/omarchy-flow" "\$@"
EOF
    chmod +x "$BIN_DIR/omarchy-flow"
    installed=1
  fi
fi

if (( installed )); then
  echo "Installed native Rust omarchy-flow to $BIN_DIR/omarchy-flow"
else
  echo "Cargo/release binary unavailable; DAEMON Flow will use monitor.py fallback cleanly."
fi
