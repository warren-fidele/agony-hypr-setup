#!/usr/bin/env bash

set -euo pipefail

# ==========================================
# Arch Setup Installer
# ==========================================

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(cd -- "$SCRIPT_DIR/.." && pwd)"

echo "=========================================="
echo "        Arch Setup Installer"
echo "=========================================="
echo
echo "Repository: $REPO_DIR"
echo

# ------------------------------------------
# Check we're running on Arch
# ------------------------------------------

if [[ ! -f /etc/arch-release ]]; then
    echo "ERROR: This script is intended for Arch Linux."
    exit 1
fi

# ------------------------------------------
# Check required files
# ------------------------------------------

if [[ ! -f "$REPO_DIR/packages/official.txt" ]]; then
    echo "ERROR: packages/official.txt not found."
    exit 1
fi

if [[ ! -f "$REPO_DIR/packages/aur.txt" ]]; then
    echo "ERROR: packages/aur.txt not found."
    exit 1
fi

# ------------------------------------------
# Ask for confirmation
# ------------------------------------------

echo "This will install the packages and"
echo "configuration contained in this repository."
echo
read -rp "Continue? [y/N]: " answer

if [[ ! "$answer" =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
fi

echo

# ------------------------------------------
# 1. Update package databases
# ------------------------------------------

echo "[1/6] Updating package databases..."

sudo pacman -Sy

# ------------------------------------------
# 2. Install official packages
# ------------------------------------------

echo "[2/6] Installing official packages..."

sudo pacman -S --needed - < "$REPO_DIR/packages/official.txt"

# ------------------------------------------
# 3. Install AUR helper
# ------------------------------------------

echo "[3/6] Checking for AUR helper..."

if command -v yay >/dev/null 2>&1; then
    AUR_HELPER="yay"

elif command -v paru >/dev/null 2>&1; then
    AUR_HELPER="paru"

else
    echo
    echo "No AUR helper found."
    echo "Installing yay..."

    TEMP_DIR="$(mktemp -d)"

    trap 'rm -rf "$TEMP_DIR"' EXIT

    git clone https://aur.archlinux.org/yay.git "$TEMP_DIR/yay"

    (
        cd "$TEMP_DIR/yay"
        makepkg -si --noconfirm
    )

    AUR_HELPER="yay"
fi

echo "Using AUR helper: $AUR_HELPER"

# ------------------------------------------
# 4. Install AUR packages
# ------------------------------------------

echo "[4/6] Installing AUR packages..."

if [[ -s "$REPO_DIR/packages/aur.txt" ]]; then
    "$AUR_HELPER" -S --needed - < "$REPO_DIR/packages/aur.txt"
else
    echo "No AUR packages to install."
fi

# ------------------------------------------
# 5. Restore home configuration
# ------------------------------------------

echo "[5/6] Restoring home configuration..."

# .config
if [[ -d "$REPO_DIR/home/.config" ]]; then
    mkdir -p "$HOME/.config"

    cp -a "$REPO_DIR/home/.config/." "$HOME/.config/"
fi

# Shell configuration
for file in .bashrc .profile .bash_profile; do
    if [[ -f "$REPO_DIR/home/$file" ]]; then
        cp -f "$REPO_DIR/home/$file" "$HOME/$file"
    fi
done

# Make sure the user owns their files
chown -R "$USER:$USER" "$HOME/.config" 2>/dev/null || true

# ------------------------------------------
# 6. Restore system configuration/services
# ------------------------------------------

echo "[6/6] Restoring system configuration..."

# IMPORTANT:
# These are copied individually rather than blindly
# replacing the entire /etc directory.

for file in pacman.conf mkinitcpio.conf environment; do
    if [[ -f "$REPO_DIR/etc/$file" ]]; then
        echo "Restoring /etc/$file"
        sudo cp -f "$REPO_DIR/etc/$file" "/etc/$file"
    fi
done

# Restore udev rules
if [[ -d "$REPO_DIR/etc/udev" ]]; then
    sudo cp -a "$REPO_DIR/etc/udev/." /etc/udev/
fi

# Restore custom systemd configuration
if [[ -d "$REPO_DIR/etc/systemd/system" ]]; then
    sudo cp -a "$REPO_DIR/etc/systemd/system/." /etc/systemd/system/
    sudo systemctl daemon-reload
fi

# ------------------------------------------
# Restore enabled services
# ------------------------------------------

if [[ -f "$REPO_DIR/services.txt" ]]; then

    echo
    echo "Restoring enabled services..."

    while IFS= read -r service; do

        # Skip empty lines
        [[ -z "$service" ]] && continue

        # Only enable units that actually exist
        if systemctl list-unit-files "$service" --no-legend \
            | grep -q "^$service"; then

            echo "Enabling $service"
            sudo systemctl enable "$service"

        else
            echo "Skipping unavailable service: $service"
        fi

    done < "$REPO_DIR/services.txt"

fi

# ------------------------------------------
# Done
# ------------------------------------------

echo
echo "=========================================="
echo "        Installation complete"
echo "=========================================="
echo
echo "You should reboot before using the restored"
echo "environment:"
echo
echo "    reboot"
echo
