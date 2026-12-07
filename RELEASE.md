# FLOW v0.5.0

**Native Rust telemetry & policy engine (`omarchy-flow`) with automatic Python fallback.**

### Highlights in v0.5.0:
- **Native Rust Engine (`rust/`)**: Ships `crates/omarchy-core` and `crates/omarchy-flow` alongside prebuilt `omarchy-flow-linux-x86_64.tar.gz` binary assets (`-72.7%` CPU time per telemetry sample, `14.1 MB` RSS).
- **Zero-Breakage QML Integration**: `Service.qml` and `Panel.qml` automatically execute `~/.local/bin/omarchy-flow` when present and fall back cleanly to `monitor.py` otherwise.
- **`SIGPIPE` Fix**: CLI binaries reset `SIGPIPE` to `SIG_DFL` for clean pipe termination.
- **Installer**: Added `install.sh` supporting prebuilt binary install and local `cargo build --release` compilation.
