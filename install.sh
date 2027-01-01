#!/usr/bin/env bash

set -euo pipefail

# Skyrim SE SteamApp ID
STEAMAPP_ID="489830"
# Skyrim 1.6.1170, as "depot manifest", in the order the launcher asks for them.
# If Keizaal moves to another version, copy the new numbers from the launcher log (main.log).
DEPOTS=(
  "489831 8442952117333549665"
  "489832 8042843504692938467"
  "489833 1914580699073641964"
)

script_dir=$(dirname "$(realpath "$0")")
steam_log="${HOME}/.steam/steam/logs/console_log.txt"

if ! command -v protontricks >/dev/null; then
  echo "protontricks command is missing." >&2
  exit 1
fi

if ! pgrep -x steam >/dev/null || [[ ! -f "${steam_log}" ]]; then
  echo "Start Steam and sign in first (Flatpak and Snap versions are not supported)." >&2
  exit 1
fi

prefix_dir=$(protontricks -c 'echo "$WINEPREFIX"' "${STEAMAPP_ID}")

if [[ ! -d "${prefix_dir}" ]]; then
  echo "Prefix directory not found: ${prefix_dir}" >&2
  echo "Launch Skyrim SE once from Steam to initialize" >&2
  exit 1
fi

# Install dependencies
protontricks "${STEAMAPP_ID}" -q d3dcompiler_47 vcrun2022

# Wine has no cmdkey.exe, and the Nexus Mods sign-in fails without it
cmdkey_path="${prefix_dir}/drive_c/windows/system32/cmdkey.exe"
if [[ ! -e "${cmdkey_path}" ]]; then
  cp "${script_dir}/cmdkey.exe" "${cmdkey_path}"
fi

# Initialize temporary directory
tmp_dir=$(mktemp -d)
trap 'rm -rf "${tmp_dir}"' EXIT

# Where the installer puts the launcher
keizaal_path="${prefix_dir}/drive_c/users/steamuser/AppData/Local/Programs/skyrim-rp-launcher/keizaal-online.exe"

# Install Keizaal launcher
if [[ ! -f "${keizaal_path}" ]]; then
  echo "Keep the default folder, and close the launcher if it opens by itself."
  keizaal_exe_file="${tmp_dir}/keizaal.exe"
  curl -fL "https://keizaal.com/api/launcher" -o "${keizaal_exe_file}"
  protontricks-launch --appid "${STEAMAPP_ID}" "${keizaal_exe_file}"
fi

# Check that the launcher is really there
if [[ ! -f "${keizaal_path}" ]]; then
  echo "Installation failed, file not found: ${keizaal_path}" >&2
  exit 1
fi

# The menu entry starts the launcher through this script, so that its updates can finish
start_script="${HOME}/.local/bin/keizaal-online.sh"
install -D "${script_dir}/keizaal-online.sh" "${start_script}"

# Create menu entry
apps_dir="${HOME}/.local/share/applications"
mkdir -p "${apps_dir}"

# It also receives the Discord login (skyrim-rp://) and Nexus downloads (nxm://)
# shortcut: no quotes in Exec because xdg-open breaks on them, so paths with spaces do not work
cat >"${apps_dir}/keizaal.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Keizaal Online
Exec=${start_script} ${keizaal_path} --no-sandbox %u
MimeType=x-scheme-handler/skyrim-rp;x-scheme-handler/nxm;
Categories=Game;
EOF

xdg-mime default keizaal.desktop x-scheme-handler/skyrim-rp x-scheme-handler/nxm

# shortcut: default install location only, change it here and in uninstall.sh if you pick another one
if [[ -f "${prefix_dir}/drive_c/Modding/Keizaal/Stock Game/SkyrimSE.exe" ]]; then
  echo "Done. Open Keizaal Online from your app menu."
  exit 0
fi

# The launcher cannot reach the Linux Steam, so download the game here and hand it over
steamapps_dir="${prefix_dir%/compatdata/*}"
staging_dir="${steamapps_dir}/keizaal-depots"
mkdir -p "${staging_dir}"

# Print the lines added to a log after a given line number
new_lines() {
  tail -n "+$(($2 + 1))" "$1" 2>/dev/null || true
}

for entry in "${DEPOTS[@]}"; do
  read -r depot manifest <<<"${entry}"
  if [[ -d "${staging_dir}/${depot}_${manifest}" ]]; then
    continue
  fi
  echo "Downloading depot ${depot} with Steam (this can take a while)..."
  start=$(wc -l <"${steam_log}")
  steam -console +download_depot "${STEAMAPP_ID}" "${depot}" "${manifest}" >/dev/null 2>&1
  while true; do
    result=$(new_lines "${steam_log}" "${start}" | grep -E "Depot download (complete.*manifest ${manifest}|failed)" || true)
    if [[ "${result}" == *failed* ]]; then
      echo "Steam error: ${result}" >&2
      exit 1
    elif [[ -n "${result}" ]]; then
      break
    fi
    sleep 1
  done
  # Steam prints the folder between quotes, with some backslashes
  folder=$(cut -d'"' -f2 <<<"${result}" | tail -n 1 | tr '\\' '/')
  # Move in two steps, so that an interrupted copy is never taken for a complete one
  rm -rf "${staging_dir}/${depot}_${manifest}.part"
  mv -T "${folder}" "${staging_dir}/${depot}_${manifest}.part"
  mv -T "${staging_dir}/${depot}_${manifest}.part" "${staging_dir}/${depot}_${manifest}"
done

# The launcher deletes any depot already there when it asks for it, so move each one just after
launcher_log="${prefix_dir}/drive_c/users/steamuser/AppData/Roaming/skyrim-rp-launcher/logs/main.log"
start=0
if [[ -f "${launcher_log}" ]]; then
  start=$(wc -l <"${launcher_log}")
fi
content_dir="${steamapps_dir}/content/app_${STEAMAPP_ID}"
mkdir -p "${content_dir}"

echo
echo "Now open Keizaal Online from your app menu and start the One-click install."
echo "Keep C:\\Modding\\Keizaal as the location, and leave this script running."

for entry in "${DEPOTS[@]}"; do
  read -r depot manifest <<<"${entry}"
  until request=$(new_lines "${launcher_log}" "${start}" | grep -o "download_depot ${STEAMAPP_ID} ${depot} [0-9]*"); do
    sleep 1
  done
  if [[ "${request}" != *" ${manifest}"* ]]; then
    echo "Keizaal now needs another Skyrim version. Update DEPOTS in install.sh with:" >&2
    echo "${request}" >&2
    exit 1
  fi
  sleep 2
  mv -T "${staging_dir}/${depot}_${manifest}" "${content_dir}/depot_${depot}"
  echo "Depot ${depot} handed over to the launcher."
done
rm -rf "${staging_dir}"

echo "Done. Continue in the launcher: Nexus Mods, mods, then PLAY."
