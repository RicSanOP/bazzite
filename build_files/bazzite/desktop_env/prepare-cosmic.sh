#!/usr/bin/env bash
#
# Prepare the BlueBuild fedora-cosmic base image to match Universal Blue's
# base image expectations (repos, directories, and base plumbing) before
# Bazzite's build scripts run.
#
set -xeuo pipefail

echo "::group::Prepare COSMIC base image"
trap 'echo "::endgroup::"' EXIT

# -- Add negativo17 fedora-multimedia repo (pre-shipped in ublue-os base images) --
if [[ ! -f /etc/yum.repos.d/fedora-multimedia.repo ]]; then
    echo "==> Adding negativo17 fedora-multimedia repository..."
    dnf5 -y config-manager addrepo \
        --from-repofile=https://negativo17.org
    dnf5 config-manager disable 'fedora-multimedia*'
fi
