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
if ! grep -q fedora-multimedia <(dnf5 repolist); then
    dnf5 config-manager setopt fedora-multimedia.enabled=1 ||
        dnf5 config-manager addrepo --from-repofile="https://negativo17.org/repos/fedora-multimedia.repo"
fi
