# vim: set ft=make :

# Restore Bazzite customized DE settings
restore-cosmic-de-settings:
    #!/usr/bin/bash
    echo "Restoring Bazzite COSMIC desktop settings from /etc/skel/.config/cosmic..."
    mkdir -p "${HOME}/.config/cosmic"
    cp -rf /etc/skel/.config/cosmic/. "${HOME}/.config/cosmic/"
    echo "You may need to log out and log in again for all changes to take effect."
