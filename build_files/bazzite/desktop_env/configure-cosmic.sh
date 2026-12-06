#!/usr/bin/env bash
#
# Apply COSMIC-specific modifications for Bazzite.
#
# Configure COSMIC desktop environment: Installs/removes/swaps packages
# and configures default layout/wallpaper.
#
set -xeuo pipefail

# -- Install COSMIC packages --
# Install supporting utilities for the COSMIC desktop environment.
echo "==> Installing COSMIC packages..."

dnf5 -y install \
    gnome-disk-utility \
    openssh-askpass \
    firewall-config \
    rom-properties-gtk4 \
    zenity
