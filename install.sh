#!/usr/bin/env bash
# TrainerDash for Linux — installs the latest release for the current user.
#
#   curl -fsSL https://raw.githubusercontent.com/vcanonici/TrainerDash-Releases/main/install.sh | bash
#   bash install.sh --version 0.1.0     a specific release
#   bash install.sh --uninstall         remove the app and shortcuts (keeps your rides); add --purge to delete them
#
# Options: --no-system-deps (skip the package manager), --yes (don't ask before using sudo), --help.
#
# What it does: checks/installs system packages (BlueZ, Electron runtime libraries), downloads the release
# package, verifies its SHA-256, installs it to ~/.local/share/trainerdash with a menu entry, a desktop shortcut
# and a `trainerdash` command. The app updates itself afterwards. No root needed except for missing packages.
set -euo pipefail

APP_ID="trainerdash"
APP_NAME="TrainerDash"
RELEASES_REPO="${TRAINERDASH_RELEASES:-vcanonici/TrainerDash-Releases}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
PREFIX="$DATA_HOME/$APP_ID"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/$APP_NAME"
BIN_DIR="$HOME/.local/bin"
APPS_DIR="$DATA_HOME/applications"
ICON_DIR="$DATA_HOME/icons/hicolor/512x512/apps"

mode=install
purge=false
system_deps=true
assume_yes=false
version=latest

bold=$'\e[1m'; dim=$'\e[2m'; green=$'\e[32m'; yellow=$'\e[33m'; red=$'\e[31m'; cyan=$'\e[36m'; reset=$'\e[0m'
[[ -t 1 ]] || { bold=; dim=; green=; yellow=; red=; cyan=; reset=; }
step() { printf '\n%s▸ %s%s\n' "$cyan$bold" "$*" "$reset"; }
ok()   { printf '  %s✓%s %s\n' "$green" "$reset" "$*"; }
warn() { printf '  %s!%s %s\n' "$yellow" "$reset" "$*"; }
die()  { printf '%s✗ %s%s\n' "$red$bold" "$*" "$reset" >&2; exit 1; }

usage() { sed -n '2,13p' "$0" 2>/dev/null | sed 's/^# \{0,1\}//' || echo 'See https://github.com/vcanonici/TrainerDash-Releases'; }

while [[ $# -gt 0 ]]; do
  case "$1" in
    --uninstall) mode=uninstall ;;
    --purge) purge=true ;;
    --no-system-deps) system_deps=false ;;
    --yes|-y) assume_yes=true ;;
    --version) version="${2:?--version needs a value}"; shift ;;
    --help|-h) usage; exit 0 ;;
    *) die "Unknown option: $1 (see --help)" ;;
  esac
  shift
done

[[ "$(uname -s)" == Linux ]] || die "The installer supports Linux only for now."
[[ $EUID -ne 0 ]] || die "Run as your user, not root (sudo is only used for missing packages)."

desktop_dir() { xdg-user-dir DESKTOP 2>/dev/null || echo "$HOME/Desktop"; }

uninstall() {
  step "Removing $APP_NAME"
  rm -rf "$PREFIX/app" "$PREFIX/app.old" "$PREFIX/src" "$PREFIX/node"
  rm -f "$APPS_DIR/$APP_ID.desktop" "$(desktop_dir)/$APP_NAME.desktop" "$BIN_DIR/$APP_ID" "$DATA_HOME"/icons/hicolor/*/apps/"$APP_ID".png
  rmdir "$PREFIX" 2>/dev/null || true
  update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
  ok "App and shortcuts removed"
  if $purge; then
    rm -rf "$CONFIG_DIR"
    ok "Rides and settings deleted ($CONFIG_DIR)"
  else
    ok "Your rides are kept in $CONFIG_DIR (use --purge to delete them)"
  fi
}

# ---------------------------------------------------------------- system packages

confirm_sudo() {
  $assume_yes && return 0
  [[ -t 0 ]] || die "System packages are missing and there is no terminal to confirm. Re-run with --yes or install: $*"
  printf '  Run with sudo: %s\n  Continue? [Y/n] ' "$*"
  read -r answer
  [[ -z "$answer" || "$answer" =~ ^[SsYy] ]] || die "Cancelled."
}

install_system_deps() {
  step "System packages"
  local manager missing=() packages=()
  if command -v apt-get >/dev/null; then
    manager=apt
    packages=(curl ca-certificates bluez libgtk-3-0 libnss3 libxss1 libasound2 libgbm1 libatk-bridge2.0-0
              libdrm2 libxkbcommon0 libsecret-1-0 xdg-user-dirs desktop-file-utils)
    for package in "${packages[@]}"; do
      # Debian 13 / Ubuntu 24.04+ renamed several libraries with a "t64" suffix (64-bit time_t transition).
      if apt-cache show "${package}t64" >/dev/null 2>&1; then package="${package}t64"; fi
      dpkg-query -W -f='${Status}' "$package" 2>/dev/null | grep -q "ok installed" || missing+=("$package")
    done
  elif command -v dnf >/dev/null; then
    manager=dnf
    packages=(curl ca-certificates bluez gtk3 nss libXScrnSaver alsa-lib mesa-libgbm at-spi2-atk libdrm libxkbcommon libsecret xdg-user-dirs desktop-file-utils)
    for package in "${packages[@]}"; do rpm -q "$package" >/dev/null 2>&1 || missing+=("$package"); done
  elif command -v pacman >/dev/null; then
    manager=pacman
    packages=(curl ca-certificates bluez bluez-utils gtk3 nss libxss alsa-lib mesa at-spi2-core libdrm libxkbcommon libsecret xdg-user-dirs desktop-file-utils)
    for package in "${packages[@]}"; do pacman -Q "$package" >/dev/null 2>&1 || missing+=("$package"); done
  elif command -v zypper >/dev/null; then
    manager=zypper
    packages=(curl ca-certificates bluez gtk3-tools mozilla-nss libXss1 alsa libgbm1 at-spi2-atk-gtk2 libdrm2 libxkbcommon0 libsecret-1-0 xdg-user-dirs desktop-file-utils)
    for package in "${packages[@]}"; do rpm -q "$package" >/dev/null 2>&1 || missing+=("$package"); done
  else
    warn "Unknown package manager: make sure curl, BlueZ and Electron's libraries (GTK3, NSS, ALSA) are installed."
    return 0
  fi
  if [[ ${#missing[@]} -eq 0 ]]; then ok "All present ($manager)"; return 0; fi
  confirm_sudo "${missing[*]}"
  case "$manager" in
    apt) sudo apt-get update -qq && sudo apt-get install -y "${missing[@]}" ;;
    dnf) sudo dnf install -y "${missing[@]}" ;;
    pacman) sudo pacman -S --needed --noconfirm "${missing[@]}" ;;
    zypper) sudo zypper --non-interactive install "${missing[@]}" ;;
  esac
  ok "Installed: ${missing[*]}"
}

check_bluetooth() {
  step "Bluetooth"
  if ! command -v bluetoothctl >/dev/null; then warn "BlueZ not found: without it the app cannot see your trainer."; return 0; fi
  if systemctl is-active --quiet bluetooth 2>/dev/null; then
    ok "bluetooth service running"
  else
    warn "The bluetooth service is stopped."
    if $assume_yes || [[ -t 0 ]]; then
      confirm_sudo "systemctl enable --now bluetooth"
      sudo systemctl enable --now bluetooth && ok "bluetooth service enabled"
    fi
  fi
  if command -v rfkill >/dev/null && rfkill list bluetooth 2>/dev/null | grep -q "Soft blocked: yes"; then
    warn "Bluetooth is blocked (rfkill). Turn it on in system settings or run: rfkill unblock bluetooth"
  fi
}

# ---------------------------------------------------------------- download

fetch_release() {
  step "Downloading TrainerDash"
  local tmp; tmp="$(mktemp -d)"
  if [[ -n "${TRAINERDASH_TARBALL:-}" ]]; then
    cp "$TRAINERDASH_TARBALL" "$tmp/app.tar.gz"
    ok "Using local package $TRAINERDASH_TARBALL"
  else
    local api="https://api.github.com/repos/$RELEASES_REPO/releases"
    local release_json
    if [[ "$version" == latest ]]; then release_json="$(curl -fsSL "$api/latest")"; else release_json="$(curl -fsSL "$api/tags/v${version#v}")"; fi
    local tag; tag="$(grep -m1 '"tag_name"' <<<"$release_json" | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/')"
    [[ -n "$tag" ]] || die "No release found in $RELEASES_REPO."
    local name="TrainerDash-${tag#v}-linux-x64.tar.gz"
    local base="https://github.com/$RELEASES_REPO/releases/download/$tag"
    printf '  %s\n' "$name"
    curl -fL --progress-bar "$base/$name" -o "$tmp/$name"
    curl -fsSL "$base/SHA256SUMS.txt" -o "$tmp/SHA256SUMS.txt"
    (cd "$tmp" && grep " \*\?$name\$" SHA256SUMS.txt | sed 's/ \*/  /' | sha256sum -c --status) || die "Checksum mismatch: download corrupted or tampered."
    ok "TrainerDash $tag downloaded (checksum verified)"
    mv "$tmp/$name" "$tmp/app.tar.gz"
  fi
  PACKAGE="$tmp/app.tar.gz"
}

# The menu entry points at the icon file itself (some systems keep a stale user icon cache that hides new icons);
# the theme copies serve docks and other launchers.
install_icons() {
  local source="$1"
  cp "$source" "$PREFIX/icon.png"
  for size in 16 32 48 64 128 256 512; do
    mkdir -p "$DATA_HOME/icons/hicolor/${size}x${size}/apps"
    cp "$source" "$DATA_HOME/icons/hicolor/${size}x${size}/apps/$APP_ID.png"
  done
  gtk-update-icon-cache -q -t -f "$DATA_HOME/icons/hicolor" 2>/dev/null || true
}

install_app() {
  step "Installing"
  mkdir -p "$PREFIX" "$APPS_DIR" "$ICON_DIR" "$BIN_DIR" "$(desktop_dir)"
  rm -rf "$PREFIX/app.new"
  mkdir -p "$PREFIX/app.new"
  tar -xzf "$PACKAGE" -C "$PREFIX/app.new" --strip-components=1
  rm -rf "$PREFIX/app"
  mv "$PREFIX/app.new" "$PREFIX/app"
  rm -rf "$(dirname "$PACKAGE")"
  if [[ -f "$PREFIX/app/resources/icon.png" ]]; then install_icons "$PREFIX/app/resources/icon.png"
  else curl -fsSL "https://raw.githubusercontent.com/$RELEASES_REPO/main/icon.png" -o "$PREFIX/icon-download.png" && install_icons "$PREFIX/icon-download.png"; fi

  # Electron's sandbox needs unprivileged user namespaces, which Ubuntu 24.04+ restricts through AppArmor.
  # The app only loads its own local page (127.0.0.1), so it runs without the extra sandbox there.
  local flags=""
  if [[ "$(cat /proc/sys/kernel/apparmor_restrict_unprivileged_userns 2>/dev/null || echo 0)" == 1 ]]; then flags=" --no-sandbox"; fi

  cat > "$BIN_DIR/$APP_ID" <<LAUNCHER
#!/usr/bin/env bash
exec "$PREFIX/app/$APP_ID"$flags "\$@"
LAUNCHER
  chmod +x "$BIN_DIR/$APP_ID"

  cat > "$APPS_DIR/$APP_ID.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=$APP_NAME
GenericName=Smart trainer dashboard
Comment=Racing dashboard, data logger and analytics for smart trainers
Exec="$PREFIX/app/$APP_ID"$flags %U
Icon=$PREFIX/icon.png
Terminal=false
Categories=Sports;Utility;
Keywords=cycling;trainer;ftms;zwift;bike;
StartupWMClass=$APP_ID
DESKTOP
  chmod +x "$APPS_DIR/$APP_ID.desktop"
  local shortcut; shortcut="$(desktop_dir)/$APP_NAME.desktop"
  cp "$APPS_DIR/$APP_ID.desktop" "$shortcut"
  chmod +x "$shortcut"
  gio set "$shortcut" metadata::trusted true >/dev/null 2>&1 || true
  update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
  ok "App in $PREFIX/app"
  ok "Shortcuts: app menu, desktop and the '$APP_ID' command"
}

main() {
  printf '%s%s installer%s\n' "$bold" "$APP_NAME" "$reset"
  if [[ "$mode" == uninstall ]]; then uninstall; return; fi
  if $system_deps; then install_system_deps; check_bluetooth; fi
  command -v curl >/dev/null || [[ -n "${TRAINERDASH_TARBALL:-}" ]] || die "curl is required."
  fetch_release
  install_app
  [[ ":$PATH:" == *":$BIN_DIR:"* ]] || warn "$BIN_DIR is not on your PATH: add it to use the '$APP_ID' command."
  printf '\n%s%s is ready!%s Open it from the app menu or the desktop. Your data lives in %s\n' "$green$bold" "$APP_NAME" "$reset" "$CONFIG_DIR"
}

main
