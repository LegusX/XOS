sudo dnf config-manager addrepo --from-repofile=https://repository.mullvad.net/rpm/stable/mullvad.repo

dnf install -y --skip-unavailable mullvad-vpn tailscale

# systemctl enable mullvad-daemon.service && \
# systemctl enable mullvad-early-boot-blocking.service

mkdir -p /usr/lib/opt
mv "/opt/Mullvad VPN" "/usr/lib/opt/Mullvad VPN"
rm -rf /opt
ln -s /var/opt /opt
