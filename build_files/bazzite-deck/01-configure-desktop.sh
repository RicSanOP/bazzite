#!/usr/bin/env bash
#
# Configure display manager and desktop environment for Bazzite Deck.
#
# Installs sddm, removes conflicting packages, applies KDE, GNOME, or COSMIC
# presets based on the base image, and enables sddm as the default.
#
set -xeuo pipefail

echo "::group::Configure desktop environments (Deck)"
trap 'echo "::endgroup::"' EXIT

# -- Install sddm display manager --
# Replace the default display manager with sddm for Bazzite.
echo "==> Installing sddm display manager..."
dnf5 -y -v --setopt=debuglevel=10 install sddm

# -- Remove conflicting packages --
# Remove packages that conflict with the Bazzite desktop experience.
echo "==> Removing conflicting packages..."
dnf5 -y remove \
    jupiter-sd-mounting-btrfs \
    ds-inhibit \
    plasma-login-manager

# -- Configure KDE, GNOME, or COSMIC presets --
# Apply image-specific desktop presets.
echo "==> Configuring desktop presets..."
if [[ "${BASE_IMAGE_NAME}" == "kinoite" ]]; then
    dnf5 -y remove steamdeck-kde-presets-desktop
    dnf5 -y install steamdeck-kde-presets
elif [[ "${BASE_IMAGE_NAME}" == "silverblue" ]]; then
    ln -sf /usr/share/wallpapers/convergence.jxl /usr/share/backgrounds/default.jxl
    ln -sf /usr/share/wallpapers/convergence.jxl /usr/share/backgrounds/default-dark.jxl
    rm -f /usr/share/backgrounds/default.xml
    dnf5 -y remove malcontent-control
elif [[ "${BASE_IMAGE_NAME}" == "cosmic" ]]; then
    echo "    No Deck desktop presets required for COSMIC."
fi

# -- Disable native display managers --
# GDM and cosmic-greeter conflict with sddm; disable them on derived images.
echo "==> Disabling conflicting display managers..."
if [[ "${BASE_IMAGE_NAME}" == "silverblue" ]]; then
    systemctl disable gdm.service
elif [[ "${BASE_IMAGE_NAME}" == "cosmic" ]]; then
    systemctl disable cosmic-greeter.service
fi

# -- Enable sddm --
# Activate sddm as the default display manager.
echo "==> Enabling sddm..."
systemctl enable --force sddm.service
