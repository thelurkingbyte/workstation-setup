#!/usr/bin/env bash
# Install the default SilentSDDM layout with one random wallpaper shared by
# SDDM and the current GNOME user's desktop.
set -Eeuo pipefail

REPO_URL="https://github.com/uiriansan/SilentSDDM/archive/refs/heads/main.tar.gz"
THEME_NAME="silent"
THEME_DIR="/usr/share/sddm/themes/${THEME_NAME}"
SDDM_CONF="/etc/sddm.conf"
BACKUP_DIR="/var/backups/workstation-ubuntu-theme"
TMP_DIR="$(mktemp -d)"
SELECTED_WALLPAPER=""
ROLLBACK_NEEDED=0

log() { printf '\n[workstation-theme] %s\n' "$*"; }
die() { printf '[workstation-theme] ERROR: %s\n' "$*" >&2; exit 1; }
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

[[ $EUID -eq 0 ]] || die "Run with sudo: curl -fsSL <installer-url> | sudo bash"
command -v apt-get >/dev/null || die "This installer currently supports Ubuntu/Debian systems using apt."
command -v systemctl >/dev/null || die "systemd is required."
command -v curl >/dev/null || die "curl is required."

if [[ -z "${SUDO_USER:-}" || "$SUDO_USER" == "root" ]]; then
  die "Run this through sudo from your GNOME desktop user; do not log in as root."
fi
USER_ID="$(id -u "$SUDO_USER")"
USER_HOME="$(getent passwd "$SUDO_USER" | cut -d: -f6)"
[[ -n "$USER_HOME" && -d "$USER_HOME" ]] || die "Could not resolve the invoking user's home directory."

log "Checking wallpaper library..."
mapfile -d '' WALLPAPERS < <(
  find /usr/share/wallpapers -type f \(
    -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp'
  \) -print0 2>/dev/null | sort -z
)
(("${#WALLPAPERS[@]}" > 0)) || die "No JPG, PNG, or WebP wallpapers found under /usr/share/wallpapers."
SELECTED_WALLPAPER="${WALLPAPERS[$((RANDOM % ${#WALLPAPERS[@]}))]}"
WALLPAPER_NAME="workstation-wallpaper.${SELECTED_WALLPAPER##*.}"
WALLPAPER_NAME="${WALLPAPER_NAME,,}"

log "Installing required packages..."
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y sddm curl ca-certificates qt6-svg qt6-virtualkeyboard qt6-multimedia qml6-module-qtquick-controls qml6-module-qtquick-layouts qml6-module-qtquick-templates qml6-module-qtquick-window qml6-module-qtquick-virtualkeyboard qml6-module-qtmultimedia

log "Downloading SilentSDDM source..."
curl -fL --retry 3 "$REPO_URL" -o "$TMP_DIR/silentsddm.tar.gz"
mkdir "$TMP_DIR/source"
tar -xzf "$TMP_DIR/silentsddm.tar.gz" -C "$TMP_DIR/source" --strip-components=1
[[ -f "$TMP_DIR/source/Main.qml" && -f "$TMP_DIR/source/configs/default.conf" ]] || die "Downloaded source is missing required SilentSDDM files."

# Keep the upstream default layout only. Other appearance/config presets are
# deliberately excluded from the installed theme.
find "$TMP_DIR/source/configs" -maxdepth 1 -type f ! -name 'default.conf' -delete
rm -rf "$TMP_DIR/source/docs" "$TMP_DIR/source/nix" "$TMP_DIR/source/test.sh" "$TMP_DIR/source/flake.nix" "$TMP_DIR/source/flake.lock" "$TMP_DIR/source/default.nix"
# The default config references smoky.jpg; point both SDDM screens at the same
# selected image. The image itself is copied into the theme's backgrounds dir.
mkdir -p "$TMP_DIR/source/backgrounds"
cp -- "$SELECTED_WALLPAPER" "$TMP_DIR/source/backgrounds/$WALLPAPER_NAME"
sed -i -E "s|^([[:space:]]*background[[:space:]]*=[[:space:]]*).*$|\1\"$WALLPAPER_NAME\"|" "$TMP_DIR/source/configs/default.conf"

# Ensure the theme always loads the one retained configuration.
if ! grep -q '^ConfigFile=configs/default.conf

log "Backing up existing SDDM configuration..."
mkdir -p "$BACKUP_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
if [[ -d "$THEME_DIR" ]]; then
  cp -a "$THEME_DIR" "$BACKUP_DIR/silent-theme-$STAMP"
fi
if [[ -f "$SDDM_CONF" ]]; then
  cp -a "$SDDM_CONF" "$BACKUP_DIR/sddm.conf-$STAMP"
fi

log "Installing the theme..."
install -d "$THEME_DIR"
cp -a "$TMP_DIR/source/." "$THEME_DIR/"
# SilentSDDM uses the bundled Red Hat typefaces; install both static and variable families.
install -d /usr/share/fonts/redhat /usr/share/fonts/redhat-vf
cp -a "$THEME_DIR/fonts/redhat/." /usr/share/fonts/redhat/
cp -a "$THEME_DIR/fonts/redhat-vf/." /usr/share/fonts/redhat-vf/
fc-cache -f >/dev/null 2>&1 || true
ROLLBACK_NEEDED=1

# Use the SDDM drop-in directory rather than destructively replacing an
# administrator's existing /etc/sddm.conf.
install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-workstation-theme.conf <<EOF
[Theme]
Current=$THEME_NAME

[General]
InputMethod=qtvirtualkeyboard
GreeterEnvironment=QML2_IMPORT_PATH=$THEME_DIR/components/,QT_IM_MODULE=qtvirtualkeyboard
EOF

log "Applying the same wallpaper to GNOME..."
GNOME_ENV=(env DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$USER_ID/bus" XDG_RUNTIME_DIR="/run/user/$USER_ID")
if [[ -S "/run/user/$USER_ID/bus" ]] && command -v gsettings >/dev/null; then
  runuser -u "$SUDO_USER" -- "${GNOME_ENV[@]}" gsettings set org.gnome.desktop.background picture-uri "file://$THEME_DIR/backgrounds/$WALLPAPER_NAME"
  runuser -u "$SUDO_USER" -- "${GNOME_ENV[@]}" gsettings set org.gnome.desktop.background picture-uri-dark "file://$THEME_DIR/backgrounds/$WALLPAPER_NAME" || true
  runuser -u "$SUDO_USER" -- "${GNOME_ENV[@]}" gsettings set org.gnome.desktop.background picture-options 'zoom' || true
else
  log "No active GNOME session bus found; SDDM is configured, but GNOME wallpaper was not changed."
fi

log "Validating SDDM configuration..."
if command -v sddm >/dev/null; then
  sddm --example-config >/dev/null 2>&1 || true
fi

log "Done. Selected wallpaper: $SELECTED_WALLPAPER"
log "SDDM will use the theme at next login. Reboot or restart SDDM only when you are ready to end the current graphical session."
log "Backups: $BACKUP_DIR"
 "$TMP_DIR/source/metadata.desktop"; then
  sed -i -E 's|^ConfigFile=.*$|ConfigFile=configs/default.conf|' "$TMP_DIR/source/metadata.desktop"
fi
# The upstream screenshot was in docs/, which is intentionally omitted.
sed -i '/^Screenshot=/d' "$TMP_DIR/source/metadata.desktop"

log "Backing up existing SDDM configuration..."
mkdir -p "$BACKUP_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
if [[ -d "$THEME_DIR" ]]; then
  cp -a "$THEME_DIR" "$BACKUP_DIR/silent-theme-$STAMP"
fi
if [[ -f "$SDDM_CONF" ]]; then
  cp -a "$SDDM_CONF" "$BACKUP_DIR/sddm.conf-$STAMP"
fi

log "Installing the theme..."
install -d "$THEME_DIR"
cp -a "$TMP_DIR/source/." "$THEME_DIR/"
ROLLBACK_NEEDED=1

# Use the SDDM drop-in directory rather than destructively replacing an
# administrator's existing /etc/sddm.conf.
install -d /etc/sddm.conf.d
cat > /etc/sddm.conf.d/10-workstation-theme.conf <<EOF
[Theme]
Current=$THEME_NAME
EOF

log "Applying the same wallpaper to GNOME..."
GNOME_ENV=(env DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$USER_ID/bus" XDG_RUNTIME_DIR="/run/user/$USER_ID")
if [[ -S "/run/user/$USER_ID/bus" ]] && command -v gsettings >/dev/null; then
  runuser -u "$SUDO_USER" -- "${GNOME_ENV[@]}" gsettings set org.gnome.desktop.background picture-uri "file://$THEME_DIR/backgrounds/$WALLPAPER_NAME"
  runuser -u "$SUDO_USER" -- "${GNOME_ENV[@]}" gsettings set org.gnome.desktop.background picture-uri-dark "file://$THEME_DIR/backgrounds/$WALLPAPER_NAME" || true
  runuser -u "$SUDO_USER" -- "${GNOME_ENV[@]}" gsettings set org.gnome.desktop.background picture-options 'zoom' || true
else
  log "No active GNOME session bus found; SDDM is configured, but GNOME wallpaper was not changed."
fi

log "Validating SDDM configuration..."
if command -v sddm >/dev/null; then
  sddm --example-config >/dev/null 2>&1 || true
fi

log "Done. Selected wallpaper: $SELECTED_WALLPAPER"
log "SDDM will use the theme at next login. Reboot or restart SDDM only when you are ready to end the current graphical session."
log "Backups: $BACKUP_DIR"
