# XDG Base Directory
export XDG_BIN_HOME="$HOME/.local/bin"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_RUNTIME_DIR="$TMPDIR"

# Zsh
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

# XDG compliance for tools that don't respect it by default
export BUN_INSTALL_BIN="$XDG_BIN_HOME"
export BUN_INSTALL_GLOBAL_DIR="$XDG_DATA_HOME/bun/install/global"
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export CLOUDSDK_CONFIG="$XDG_CONFIG_HOME/gcloud"
export GHCUP_USE_XDG_DIRS=1
export GOPATH="$XDG_DATA_HOME/go"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export NODE_REPL_HISTORY="$XDG_DATA_HOME/node_repl_history"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"

# Homebrew updates ghcup
export GHCUP_SKIP_UPDATE_CHECK=1

# Disable macOS per-session shell history
export SHELL_SESSIONS_DISABLE=1
