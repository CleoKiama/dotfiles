# Rustup only writes the fish variant after a fresh toolchain install, and
# config.fish already puts ~/.cargo/bin on PATH, so source it only if present.
test -f "$HOME/.cargo/env.fish"; and source "$HOME/.cargo/env.fish"
