#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# VS Code
rpm --import https://packages.microsoft.com/keys/microsoft.asc &&
echo -e "[code]\nname=Visual Studio Code\nbaseurl=https://packages.microsoft.com/yumrepos/vscode\nenabled=1\nautorefresh=1\ntype=rpm-md\ngpgcheck=1\ngpgkey=https://packages.microsoft.com/keys/microsoft.asc" | sudo tee /etc/yum.repos.d/vscode.repo > /dev/null

sudo dnf config-manager addrepo --from-repofile=https://repository.mullvad.net/rpm/stable/mullvad.repo

dnf copr enable -y scottames/awww
dnf copr enable -y antros/yadm 

dnf install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release terra-gpg-keys

dnf install -y --skip-unavailable \
    zsh \
    yadm \
    helix \
    dotnet-sdk-10.0 \

dnf remove -y \
    waybar \
    sddm \
    rofi \
    pipewire-config-raop

source ./desktop.sh
source ./gui_apps.sh
source ./networking.sh

groupadd -f greeter

# Create default account
useradd --create-home \
    --home-dir /var/home/logan \
    --groups wheel,greeter \
    --shell /usr/bin/zsh \
    logan

# Set up DMS for the default user's systemd session
mkdir -p /usr/lib/systemd/user/niri.service.wants

ln -sf \
    /usr/lib/systemd/user/dms.service \
    /usr/lib/systemd/user/niri.service.wants/dms.service

chown -R logan:logan /var/home/logan/.config

# System services
systemctl --root=/ enable greetd.service

# Ensure keyring is set up properly
authselect enable-feature with-pam-gnome-keyring
authselect apply-changes