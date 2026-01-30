FROM --platform=linux/arm64 quay.io/fedora/fedora-bootc:43

COPY fex/AppConfig/AppConfig/ /usr/share/fex-emu/AppConfig/
COPY fex/Config.json /usr/share/fex-emu/Config.json

RUN <<EORUN

set -xeuo pipefail

dnf -y install --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release dnf5-plugins
dnf config-manager setopt fedora-cisco-openh264.enabled=1
dnf -y install \
  systemd-container \
  NetworkManager \
  openssh-server \
  steam-device-rules \
  gamescope \
  gamescope-session-steam \
  fex-emu fex-emu-rootfs-fedora \
  box64 \
  @kde-desktop-environment \
  sddm-wayland-plasma \
  firefox
rm -r /usr/lib/binfmt.d/* # Might not be needed
dnf -y install binfmt-dispatcher
dnf -y download --forcearch=x86_64 steam
rpm -i --ignorearch --nodeps ./steam*.rpm
dnf clean all
systemctl enable sddm

dnf clean all

rm /var/{log,cache,lib}/* ./steam*.rpm -rf

bootc container lint

EORUN

LABEL containers.bootc 1
LABEL ostree.bootable 1
