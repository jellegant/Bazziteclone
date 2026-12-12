#!/usr/bin/env bash
set -euo pipefail

# Ensure Flathub remote is active
flatpak remote-add --if-not-exists flathub https://flathub.org

# Install Desktop Mode gaming, save backup, and utility Flatpaks
FLATPAKS=(
  "com.heroicgameslauncher.hgl"       # Heroic Games Launcher (Epic/GOG/Amazon + SteamGridDB)
  "com.usebottles.bottles"            # Bottles (Standalone Windows .exe & EA App installer)
  "com.mtkennerly.ludusavi"           # Ludusavi (Automated local game save backups)
  "com.moonlight_stream.Moonlight"    # Moonlight (4K PC game streaming)
  "net.davidotek.pupgui2"             # ProtonUp-Qt (GE-Proton & Wine-GE manager)
  "com.github.tchx84.Flatseal"        # Flatseal (Flatpak permissions GUI)
  "io.github.peazip.PeaZip"           # PeaZip (Extract .zip, .7z, .rar game archives)
  "io.github.flattool.Warehouse"      # Warehouse (Manage & back up Flatpaks)
)

for app in "${FLATPAKS[@]}"; do
  flatpak install -y --noninteractive flathub "$app" || true
done

# Pre-configure Flatpak drive permissions for Bottles and Heroic (SD Card & external USB drives)
flatpak override --system --filesystem=/run/media com.usebottles.bottles
flatpak override --system --filesystem=/run/media com.heroicgameslauncher.hgl

# Automatically install Decky Loader for the primary user (UID 1000)
PRIMARY_USER=$(id -nu 1000 || true)
if [ -n "$PRIMARY_USER" ]; then
  su - "$PRIMARY_USER" -c "curl -L https://github.com | sh" || true
  
  # Download the latest MAKO Decky plugin ZIP into ~/Downloads for easy 1-click install in Decky
  MAKO_ZIP_URL=$(curl -s https://github.com | jq -r '.assets[] | select(.name | endswith(".zip")) | .browser_download_url' | head -n 1)
  if [ -n "$MAKO_ZIP_URL" ]; then
    su - "$PRIMARY_USER" -c "curl -L '$MAKO_ZIP_URL' -o ~/Downloads/MAKO-Decky-Plugin.zip" || true
  fi
fi
