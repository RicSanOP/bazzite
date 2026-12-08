#!/usr/bin/env bash
#
# Prepare the BlueBuild fedora-cosmic base image to achieve full parity with
# Universal Blue's ublue-os/main base image before Bazzite's build scripts run.
#
set -xeuo pipefail

echo "::group::Prepare COSMIC base image"
trap 'echo "::endgroup::"' EXIT

# -- 1. Replace /usr/bin/dnf symlink with a regular wrapper file so:
#       a) early scripts calling `dnf` (e.g. 00-version-lock.sh) still work, and
#       b) `cp --force` of system_files/overrides/usr/bin/dnf later in build.sh
#          does not follow the symlink and overwrite the /usr/bin/dnf5 binary.
if [[ -L /usr/bin/dnf ]]; then
    rm -f /usr/bin/dnf
    printf '#!/usr/bin/bash\nexec /usr/bin/dnf5 "$@"\n' > /usr/bin/dnf
    chmod 0755 /usr/bin/dnf
fi

# -- 2. Remove conflicting ublue-os-udev-rules pre-installed on BlueBuild's base image
#       (ublue-os/main only installs this on Fedora <= 44; on F45 it conflicts with Bazzite)
if rpm -q ublue-os-udev-rules >/dev/null 2>&1; then
    dnf5 -y remove ublue-os-udev-rules
fi

# -- 3. Enable ublue-os COPRs and install missing core ublue-os-* packages
dnf5 -y copr enable ublue-os/packages
dnf5 -y copr enable ublue-os/staging
dnf5 -y copr enable ublue-os/akmods

dnf5 -y install \
    ublue-os-just \
    ublue-os-luks \
    ublue-os-signing \
    ublue-os-update-services
    
# Replace BlueBuild's container policy.json with ublue-os-signing's policy if present
if [[ -f /usr/etc/containers/policy.json ]]; then
    cp -f /usr/etc/containers/policy.json /etc/containers/policy.json
fi

# Remove ublue-os/packages and ublue-os/staging COPRs after install (matching ublue-os/main post-install.sh)
# Note: ublue-os/akmods is kept enabled here because Bazzite's finalize.sh disables it explicitly.
dnf5 -y copr remove ublue-os/staging
dnf5 -y copr remove ublue-os/packages

# -- 4. Install any remaining base packages expected from ublue-os/main & Kinoite/Silverblue
dnf5 -y install --skip-unavailable \
    bluez-obexd \
    google-noto-sans-egyptian-hieroglyphs-fonts

# -- 5. Configure rpm-ostree staged updates & unmask timer (matching ublue-os/main post-install.sh)
cp -f /usr/share/ublue-os/update-services/etc/rpm-ostreed.conf /etc/rpm-ostreed.conf
systemctl unmask rpm-ostreed-automatic.timer
systemctl enable rpm-ostreed-automatic.timer

# -- 6. Add linuxbrew to sudoers secure_path (matching ublue-os/main post-install.sh)
if ! grep -q "/home/linuxbrew/.linuxbrew/bin" /etc/sudoers; then
    sed -Ei "s/secure_path = (.*)/secure_path = \1:\/home\/linuxbrew\/.linuxbrew\/bin/" /etc/sudoers
fi

# -- 7. Ensure Flathub remote is configured out of the box (matching ublue-os/main install.sh)
mkdir -p /etc/flatpak/remotes.d/
curl --retry 3 -Lo /etc/flatpak/remotes.d/flathub.flatpakrepo https://dl.flathub.org/repo/flathub.flatpakrepo

# -- 8. Ensure negativo17 fedora-multimedia repo exists (expected by Bazzite's finalize.sh)
if ! grep -q fedora-multimedia <(dnf5 repolist); then
    dnf5 config-manager setopt fedora-multimedia.enabled=1 ||
        dnf5 config-manager addrepo --from-repofile="https://negativo17.org/repos/fedora-multimedia.repo"
fi
dnf5 config-manager setopt fedora-multimedia.priority=90

# -- 9. Replace BlueBuild's container policy.json with ublue-os-signing's policy and remove /usr/etc
# (ublue-os/main's post-install.sh removes /usr/etc so `bootc container lint` passes)
if [[ -d /usr/etc ]]; then
    cp -rf /usr/etc/. /etc/
    rm -rf /usr/etc
fi
