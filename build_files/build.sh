#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages

# Packages can be installed from any enabled yum repo on the image.
# RPMfusion repos are available by default in ublue main images
# List of rpmfusion packages can be found here:
# https://mirrors.rpmfusion.org/mirrorlist?path=free/fedora/updates/43/x86_64/repoview/index.html&protocol=https&redirect=1

# this installs a package from fedora repos
dnf5 install -y tmux

# Use a COPR Example:
#
# dnf5 -y copr enable ublue-os/staging
# dnf5 -y install package
# Disable COPRs so they don't end up enabled on the final image:
# dnf5 -y copr disable ublue-os/staging

#### Example for enabling a System Unit File

systemctl enable podman.socket

# Copy custom scripts and systemd unit into /usr
cp -r /ctx/system_files/usr/* /usr/
chmod +x /usr/local/bin/first-boot-apps.sh

# Download and install the latest MAKO Renderer Vulkan layer system-wide
mkdir -p /tmp/mako
cd /tmp/mako
RELEASE_URL=$(curl -s https://github.com | \
  jq -r '.assets[] | select(.name | test("renderer.*linux|linux.*renderer|mako-renderer"; "i")) | .browser_download_url' | head -n 1)

if [ -n "$RELEASE_URL" ]; then
  curl -L "$RELEASE_URL" -o mako-renderer.tar.gz
  tar -xzf mako-renderer.tar.gz
  find . -name "*.so" -exec cp {} /usr/lib64/ \;
  mkdir -p /usr/share/vulkan/implicit_layer.d
  find . -name "*.json" -exec cp {} /usr/share/vulkan/implicit_layer.d/ \;
  sed -i 's|"library_path": ".*"|"library_path": "/usr/lib64/libmako_layer.so"|g' /usr/share/vulkan/implicit_layer.d/*.json || true
fi
rm -rf /tmp/mako

# Enable the first-boot Flatpak & Decky setup service
systemctl enable custom-first-boot.service
