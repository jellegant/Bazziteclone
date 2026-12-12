#!/bin/bash

set -ouex pipefail

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

### Install packages
dnf5 install -y tmux

#### Example for enabling a System Unit File
systemctl enable podman.socket

# Make the first-boot script executable
chmod +x /usr/bin/first-boot-apps.sh

# Download and install the latest MAKO Renderer Vulkan layer system-wide
mkdir -p /tmp/mako
cd /tmp/mako
RELEASE_URL=$(curl -fsSL https://github.com | \
  jq -r '.assets[]? | select(.name | test("renderer.*linux|linux.*renderer|mako-renderer"; "i")) | .browser_download_url' | head -n 1 || true)

if [ -n "$RELEASE_URL" ]; then
  curl -fsSL "$RELEASE_URL" -o mako-renderer.tar.gz
  tar -xzf mako-renderer.tar.gz
  find . -name "*.so" -exec cp {} /usr/lib64/ \;
  mkdir -p /usr/share/vulkan/implicit_layer.d
  find . -name "*.json" -exec cp {} /usr/share/vulkan/implicit_layer.d/ \;
  sed -i 's|"library_path": ".*"|"library_path": "/usr/lib64/libmako_layer.so"|g' /usr/share/vulkan/implicit_layer.d/*.json || true
fi
cd /
rm -rf /tmp/mako

# Enable the first-boot Flatpak & Decky setup service
systemctl enable custom-first-boot.service
