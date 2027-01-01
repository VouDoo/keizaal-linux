#!/usr/bin/env bash

set -euo pipefail

# Skyrim SE SteamApp ID
STEAMAPP_ID="489830"

prefix_dir=$(protontricks -c 'echo "$WINEPREFIX"' "${STEAMAPP_ID}")
launcher_dir="${prefix_dir}/drive_c/users/steamuser/AppData/Local/Programs/skyrim-rp-launcher"
# shortcut: default install location only, change it if you picked another one in the launcher
game_dir="${prefix_dir}/drive_c/Modding/Keizaal"

echo "This removes the Keizaal launcher and this folder (game copy, mods, any saves in it):"
echo "  ${game_dir}"
read -rp "Close Keizaal, then type 'yes' to continue: " answer
if [[ "${answer}" != "yes" ]]; then
  echo "Cancelled, nothing was removed." >&2
  exit 1
fi

# Uninstall the launcher, unless it is already gone
if [[ -f "${launcher_dir}/keizaal-online.exe" ]]; then
  protontricks-launch --appid "${STEAMAPP_ID}" "${launcher_dir}/Uninstall keizaal-online.exe"
  # The uninstaller can keep running in the background
  read -rp "Press Enter when the uninstaller has finished. "
  if [[ -f "${launcher_dir}/keizaal-online.exe" ]]; then
    echo "The launcher is still installed, stopping." >&2
    exit 1
  fi
fi

rm -rf "${game_dir}"
# Game files left by an interrupted install.sh
rm -rf "${prefix_dir%/compatdata/*}/keizaal-depots"

# Remove menu entry and link settings
rm -f "${HOME}/.local/share/applications/keizaal.desktop" "${HOME}/.local/bin/keizaal-online.sh"
mimeapps="${HOME}/.config/mimeapps.list"
if [[ -f "${mimeapps}" ]]; then
  sed -i --follow-symlinks -E '/^x-scheme-handler\/(skyrim-rp|nxm)=keizaal\.desktop;?$/d' "${mimeapps}"
fi

echo "Done. Your normal Skyrim and its saves were not touched."
