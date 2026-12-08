#!/usr/bin/env bash
#
# Prepare the BlueBuild fedora-cosmic base image to match Universal Blue's
# base image expectations (repos, directories, and base plumbing) before
# Bazzite's build scripts run.
#
set -xeuo pipefail

echo "::group::Prepare COSMIC base image"
trap 'echo "::endgroup::"' EXIT

# -- Replace /usr/bin/dnf symlink with a regular wrapper file so:
#    1) early scripts calling `dnf` (e.g. 00-version-lock.sh) still work, and
#    2) `cp --force` of system_files/overrides/usr/bin/dnf later in build.sh
#       does not follow the symlink and overwrite the /usr/bin/dnf5 binary.
if [[ -L /usr/bin/dnf ]]; then
    rm -f /usr/bin/dnf
    printf '#!/usr/bin/bash\nexec /usr/bin/dnf5 "$@"\n' > /usr/bin/dnf
    chmod 0755 /usr/bin/dnf
fi

# -- Add negativo17 fedora-multimedia repo (pre-shipped in ublue-os base images) --
if ! grep -q fedora-multimedia <(dnf5 repolist); then
    dnf5 config-manager setopt fedora-multimedia.enabled=1 ||
        dnf5 config-manager addrepo --from-repofile="https://negativo17.org/repos/fedora-multimedia.repo"
fi

# -- Enable ublue-os:akmods COPR repo (pre-shipped in ublue-os base images) --
if ! grep -q "ublue-os:akmods" <(dnf5 repolist --all); then
    dnf5 -y copr enable ublue-os/akmods
fi

# -- Install base packages pre-shipped in Fedora Kinoite/Silverblue --
# bluez-obexd (and its dependency libical) is pre-installed on Kinoite/Silverblue
# and required before Bazzite swaps in terra-bluez* using --repo terra-extras.
if ! rpm -q bluez-obexd >/dev/null 2>&1; then
    dnf5 -y install bluez-obexd
fi

# -- Remove conflicting ublue-os packages pre-installed on BlueBuild's base image --
# ublue-os-udev-rules ships 71-uinput-dev-early-creation.rules which conflicts with game-devices-udev.
if rpm -q ublue-os-udev-rules >/dev/null 2>&1; then
    dnf5 -y remove ublue-os-udev-rules
fi
