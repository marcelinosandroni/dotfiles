#!/usr/bin/env bash
# dotfiles installer — https://github.com/marcelinosandroni/dotfiles
# Applies this repo to the current machine: packages -> symlinked configs ->
# Omarchy defaults/theme -> custom systemd units.
#
# Usage: ./install.sh [omarchy|macos|windows] [--dry-run] [--skip-packages] [--link-only]
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_OS=""
DRY_RUN=0
SKIP_PACKAGES=0
LINK_ONLY=0
BACKUP_DIR="$HOME/.local/state/dotfiles/backup/$(date +%Y%m%d-%H%M%S)"

usage() {
  cat <<'EOF'
Usage: ./install.sh [omarchy|macos|windows] [options]

Target defaults to auto-detection from the current OS.

Options:
  --dry-run         Show what would change, without touching anything
  --skip-packages   Skip package installation
  --link-only       Only symlink config files (implies --skip-packages and no settings)
  -h, --help        Show this help
EOF
}

log() { printf '\n==> %s\n' "$*"; }
info() { printf '    %s\n' "$*"; }
warn() { printf '    ! %s\n' "$*" >&2; }

while (($#)); do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --skip-packages) SKIP_PACKAGES=1 ;;
    --link-only) LINK_ONLY=1; SKIP_PACKAGES=1 ;;
    -h | --help) usage; exit 0 ;;
    omarchy | linux | arch) TARGET_OS="omarchy" ;;
    macos | darwin) TARGET_OS="macos" ;;
    windows) TARGET_OS="windows" ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
  shift
done

if [[ -z $TARGET_OS ]]; then
  case "$(uname -s)" in
    Linux) TARGET_OS="omarchy" ;;
    Darwin) TARGET_OS="macos" ;;
    MINGW* | MSYS* | CYGWIN*) TARGET_OS="windows" ;;
    *)
      echo "Unsupported OS: $(uname -s)" >&2
      exit 1
      ;;
  esac
fi

backup_existing() {
  local dest=$1 rel=${1#"$HOME"/}
  [[ -e $dest || -L $dest ]] || return 0
  if ((DRY_RUN)); then
    info "would back up $rel -> ${BACKUP_DIR#"$HOME"/}/$rel"
    return 0
  fi
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  cp -a "$dest" "$BACKUP_DIR/$rel"
}

# Symlink every file under $1 (a home mirror) to the same path under $HOME.
link_tree() {
  local root=$1 rel dest src
  [[ -d $root ]] || return 0
  while IFS= read -r -d '' src; do
    rel=${src#"$root"/}
    dest="$HOME/$rel"
    if [[ -L $dest && $(readlink -f "$dest" 2>/dev/null || true) == "$(readlink -f "$src")" ]]; then
      continue
    fi
    if ((DRY_RUN)); then
      info "link $rel -> dotfiles/${src#"$REPO"/}"
      continue
    fi
    backup_existing "$dest"
    mkdir -p "$(dirname "$dest")"
    ln -sfn "$src" "$dest"
    info "link $rel"
  done < <(find "$root" -type f -print0 | sort -z)
}

run() {
  if ((DRY_RUN)); then
    printf '    %s\n' "$*"
  else
    "$@"
  fi
}

install_omarchy() {
  local base="$REPO/linux/omarchy"
  if ! command -v omarchy >/dev/null 2>&1; then
    echo "omarchy not found in PATH; this target is meant for an Omarchy desktop" >&2
    exit 1
  fi

  if ((!SKIP_PACKAGES)); then
    log "Omarchy curated packages"
    local pkg
    while IFS= read -r pkg; do
      [[ -z $pkg || $pkg == \#* ]] && continue
      if pacman -Q "$pkg" >/dev/null 2>&1; then
        continue
      fi
      info "installing curated: $pkg"
      run omarchy-pkg-add-curated "$pkg"
    done <"$base/packages/omarchy-curated.txt"

    log "Arch packages (explicit list)"
    local missing=()
    while IFS= read -r pkg; do
      [[ -z $pkg || $pkg == \#* ]] && continue
      pacman -Q "$pkg" >/dev/null 2>&1 || missing+=("$pkg")
    done <"$base/packages/pacman-explicit.txt"
    if ((${#missing[@]})); then
      info "installing ${#missing[@]} missing package(s): ${missing[*]}"
      run omarchy pkg add "${missing[@]}"
    else
      info "all packages already installed"
    fi
  fi

  log "Linking config files into $HOME"
  link_tree "$base/home"
  if ((!DRY_RUN)) && [[ -f $base/home/.local/bin/omarchy-agent-usage-hermes-native ]]; then
    chmod +x "$base/home/.local/bin/omarchy-agent-usage-hermes-native" || true
  fi

  if ((!LINK_ONLY)); then
    log "Applying Omarchy choices"
    # shellcheck source=linux/omarchy/settings.conf
    source "$base/settings.conf"
    [[ -n ${OMARCHY_THEME:-} ]] && run omarchy theme set "$OMARCHY_THEME"
    [[ -n ${OMARCHY_DEFAULT_BROWSER:-} ]] && run omarchy default browser "$OMARCHY_DEFAULT_BROWSER"
    [[ -n ${OMARCHY_DEFAULT_TERMINAL:-} ]] && run omarchy default terminal "$OMARCHY_DEFAULT_TERMINAL"
    [[ -n ${OMARCHY_DEFAULT_EDITOR:-} ]] && run omarchy default editor "$OMARCHY_DEFAULT_EDITOR"
    # Dictation is deliberately NOT applied with `omarchy default dictation`:
    # that command runs the backend's installer and opens its settings app.
    # The choice lives in the tracked file ~/.config/omarchy/defaults/dictation.
    if [[ -n ${OMARCHY_DEFAULT_AGENT:-} ]]; then
      if ((DRY_RUN)); then
        info "omarchy-default-agent --select $OMARCHY_DEFAULT_AGENT"
      elif omarchy-default-agent --installed "$OMARCHY_DEFAULT_AGENT" >/dev/null 2>&1; then
        run omarchy-default-agent --select "$OMARCHY_DEFAULT_AGENT"
      else
        warn "agent '$OMARCHY_DEFAULT_AGENT' is not installed yet; run: omarchy default agent $OMARCHY_DEFAULT_AGENT"
      fi
    fi
  fi

  log "Systemd user units"
  if command -v systemctl >/dev/null 2>&1 && systemctl --user status >/dev/null 2>&1; then
    if [[ -f "$HOME/.config/systemd/user/omarchy-hermes-native-usage.path" ]]; then
      if ((DRY_RUN)); then
        info "systemctl --user enable --now omarchy-hermes-native-usage.path"
      else
        systemctl --user daemon-reload
        systemctl --user enable --now omarchy-hermes-native-usage.path
      fi
    fi
  else
    info "systemd user session not available; skipped"
  fi

  log "Validating Hyprland config"
  if command -v hyprctl >/dev/null 2>&1 && [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]]; then
    if ((DRY_RUN)); then
      info "hyprctl reload && hyprctl configerrors"
    else
      hyprctl reload >/dev/null 2>&1 || true
      hyprctl configerrors || true
    fi
  else
    info "not inside a Hyprland session; skipped"
  fi

  if [[ -d $BACKUP_DIR ]]; then
    log "Previous files saved to ${BACKUP_DIR#"$HOME"/}"
  fi
  log "Done. Next: read POST-INSTALL.md for logins and secrets."
}

case "$TARGET_OS" in
  omarchy) install_omarchy ;;
  macos)
    echo "macOS install is not defined yet; see macos/README.md" >&2
    exit 1
    ;;
  windows)
    echo "Windows install is not defined yet; see windows/README.md" >&2
    exit 1
    ;;
esac
