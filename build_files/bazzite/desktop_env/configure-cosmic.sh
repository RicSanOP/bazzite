#!/usr/bin/env bash
#
# Apply COSMIC-specific modifications for Bazzite.
#
# Configure COSMIC desktop environment: Installs/removes/swaps packages
# and configures default layout/wallpaper.
#
set -xeuo pipefail

echo "::group::Configure COSMIC desktop environment"
trap 'echo "::endgroup::"' EXIT

# Ensure cosmic-greeter display manager is active
systemctl enable cosmic-greeter
# Enable ublue-os bootc CA trust & crypto-policies update services
systemctl enable bootc-update-ca-trust.service bootc-update-crypto-policies.service

dnf5 -y install \
    gnome-disk-utility \
    openssh-askpass \
    firewall-config \
    rom-properties-gtk4 \
    zenity
