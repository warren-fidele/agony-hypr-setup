#!/usr/bin/env bash

set -euo pipefail

# ==========================================
# Arch Setup - Update Script
# ==========================================

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"

echo "=========================================="
echo "        Updating Arch setup files"
echo "=========================================="
echo
echo "Repository: $REPO_DIR"
echo

# ------------------------------------------
# Configuration
# ------------------------------------------

# Only these ~/.config directories/files will
# be copied into the repository.
#
# DO NOT add applications here unless you have
# checked that they don't contain credentials.

CONFIG_ITEMS=(
    "hypr"
    "waybar"
    "rofi"
    "kitty"
    "gtk-3.0"
    "gtk-4.0"
    "fontconfig"
    "mimeapps.list"
    "mako"
)

# Shell files that are safe/useful to restore.
HOME_FILES=(
    ".bashrc"
    ".profile"
    ".bash_profile"
)

# ------------------------------------------
# Create directories
# ------------------------------------------

mkdir -p "$REPO_DIR/packages"
mkdir -p "$REPO_DIR/home/.config"
mkdir -p "$REPO_DIR/etc"

# ------------------------------------------
# 1. Official packages
# ------------------------------------------

echo "[1/5] Saving official packages..."

pacman -Qqe | sort > "$REPO_DIR/packages/official.txt"

# ------------------------------------------
# 2. AUR packages
# ------------------------------------------

echo "[2/5] Saving AUR packages..."

pacman -Qqm | sort > "$REPO_DIR/packages/aur.txt"

# ------------------------------------------
# 3. Desktop configuration
# ------------------------------------------

echo "[3/5] Saving desktop configuration..."

for item in "${CONFIG_ITEMS[@]}"; do

    SOURCE="$HOME/.config/$item"
    DEST="$REPO_DIR/home/.config/$item"

    if [[ -e "$SOURCE" ]]; then

        echo "  Copying ~/.config/$item"

        # Remove previous version
        rm -rf "$DEST"

        # Copy current version
        cp -a "$SOURCE" "$DEST"

    else

        echo "  Skipping ~/.config/$item (not found)"

    fi

done

# ------------------------------------------
# 4. Shell configuration
# ------------------------------------------

echo "[4/5] Saving shell configuration..."

for file in "${HOME_FILES[@]}"; do

    if [[ -f "$HOME/$file" ]]; then

        echo "  Copying ~/$file"

        cp -f "$HOME/$file" "$REPO_DIR/home/$file"

    else

        echo "  Skipping ~/$file (not found)"

    fi

done

# ------------------------------------------
# 5. System configuration
# ------------------------------------------

echo "[5/5] Saving system configuration..."

SYSTEM_FILES=(
    "pacman.conf"
    "mkinitcpio.conf"
    "environment"
)

for file in "${SYSTEM_FILES[@]}"; do

    if [[ -f "/etc/$file" ]]; then

        echo "  Copying /etc/$file"

        sudo cp -f "/etc/$file" "$REPO_DIR/etc/$file"

    else

        echo "  Skipping /etc/$file (not found)"

    fi

done

# ------------------------------------------
# udev rules
# ------------------------------------------

if [[ -d /etc/udev/rules.d ]]; then

    echo "  Copying custom udev rules..."

    mkdir -p "$REPO_DIR/etc/udev"

    sudo rm -rf "$REPO_DIR/etc/udev/rules.d"

    sudo cp -a \
        /etc/udev/rules.d \
        "$REPO_DIR/etc/udev/"

fi

# ------------------------------------------
# Custom systemd configuration
# ------------------------------------------

if [[ -d /etc/systemd/system ]]; then

    echo "  Copying custom systemd configuration..."

    mkdir -p "$REPO_DIR/etc/systemd"

    sudo rm -rf "$REPO_DIR/etc/systemd/system"

    sudo cp -a \
        /etc/systemd/system \
        "$REPO_DIR/etc/systemd/"

fi

# ------------------------------------------
# Enabled services
# ------------------------------------------

echo
echo "Saving enabled services..."

systemctl list-unit-files \
    --state=enabled \
    --no-legend \
    --no-pager \
    | awk '{print $1}' \
    | sort > "$REPO_DIR/services.txt"

# ------------------------------------------
# Fix ownership
# ------------------------------------------

echo
echo "Fixing repository ownership..."

sudo chown -R "$USER:$USER" "$REPO_DIR"

# ------------------------------------------
# Summary
# ------------------------------------------

echo
echo "=========================================="
echo "        Setup successfully updated"
echo "=========================================="
echo
echo "Official packages:"
echo "  $(wc -l < "$REPO_DIR/packages/official.txt")"
echo
echo "AUR packages:"
echo "  $(wc -l < "$REPO_DIR/packages/aur.txt")"
echo
echo "Enabled services:"
echo "  $(wc -l < "$REPO_DIR/services.txt")"
echo
echo "Desktop configs copied:"
printf '  %s\n' "${CONFIG_ITEMS[@]}"
echo
echo "=========================================="
echo "Review with:"
echo "  cd \"$REPO_DIR\""
echo "  git status"
echo "=========================================="
