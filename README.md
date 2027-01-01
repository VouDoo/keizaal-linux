# keizaal-linux

**English** | [Français](README.fr.md)

Install [Keizaal Online](https://keizaal.com), the Skyrim roleplay server, on Linux.

Keizaal officially supports Windows only. These scripts run its launcher inside Skyrim's own Proton
prefix and work around what breaks there. Keizaal uses its own copy of the game, so your
normal Skyrim files and saves are left alone.

Only tested on Arch/CachyOS so far. This project is not affiliated with
Keizaal Online or Bethesda.

## Requirements

- Steam (not Flatpak or Snap), with Skyrim Special Edition installed and launched once
- `protontricks`, `winetricks`, `curl` and `xdg-utils`
- A Steam library path without spaces
- Enough free space for a second copy of Skyrim and the mods in the Steam library, plus a temporary
  copy of the game in your home folder
- A [Nexus Mods](https://www.nexusmods.com) account (free works)
- A Discord account that has joined the [Keizaal Discord](https://discord.gg/keizaal)

## Install

With Steam open and signed in:

```bash
./install.sh
```

1. Keep the launcher's default folder, and close the launcher if it opens by itself.
2. When the script asks, open **Keizaal Online** from your app menu and start the **One-click install**.
   Keep `C:\Modding\Keizaal` as the location, and leave the script running until it says "Done".
3. In the launcher, connect Nexus Mods. Mod Organizer 2 opens and closes by itself.
4. With a free Nexus account, click "Slow download" on each page that opens.
5. Sign in with Discord, choose a server, then press **PLAY**.

If the script is interrupted, run it again: it skips what is already done.

## Play

Always start the game from **Keizaal Online**, not from Steam. Don't add or update mods yourself:
the server checks the exact list, and the launcher handles updates.

## Uninstall

```bash
./uninstall.sh
```

This removes the launcher, its menu entry and `C:\Modding\Keizaal`, including the mods and any saves
in that folder. A few small things stay in the prefix: the Windows libraries, `cmdkey.exe` and the
Nexus Mods sign-in. To remove the sign-in too, sign out of Nexus Mods in the launcher first.

## How it works

- **Game download:** the launcher cannot reach the Linux Steam client, so the script downloads
  the Skyrim version Keizaal needs through Steam, and hands the files over when the launcher asks.
  That version is set by `DEPOTS` in `install.sh`. If Keizaal changes it, the script stops and shows
  the new numbers to put there.
- **Nexus sign-in:** Mod Organizer 2 needs `cmdkey`, which Wine doesn't have. `cmdkey.exe` is a small
  replacement. Its source and build command are in `cmdkey.c`.
- **Launcher updates:** protontricks stops everything when the launcher closes, including the update it
  just started. The menu entry uses `keizaal-online.sh`, which waits for the update to finish.
- **Links:** the menu entry also opens `nxm://` links (Nexus downloads) and `skyrim-rp://` links
  (Discord login) with the launcher.

## Troubleshooting

| Problem | What to check |
|---|---|
| Stuck on "Waiting for Steam to start Game data..." | `install.sh` must be running during the One-click install |
| Mod Organizer 2 closes after a few seconds, without signing in | `windows/system32/cmdkey.exe` must exist in the prefix. Run `install.sh` again |
| "Restart & Update" closes the launcher, but the version stays the same | Get the latest version of this project and run `install.sh` again |
| "Slow download" does nothing | `xdg-mime query default x-scheme-handler/nxm` must print `keizaal.desktop` |
| Launch blocked by "Mod conflicts" with `cc...` and `_ResourcePack` files | Click **Repair**: they are official extras that the server doesn't use |
| Stuck on Skyrim's main menu | Never click New, Continue or Load. Press `F2` to show the Keizaal screen, or choose another server in the launcher |
| Keyboard and mouse ignored in game | Some keyboards are detected as gamepads. Close the game and set `bGamepadEnable=0` in `Modding/Keizaal/ModOrganizer/profiles/Keizaal Online/skyrimprefs.ini` |

The prefix is `<Steam library>/steamapps/compatdata/489830/pfx/drive_c/`. Logs:

- Launcher: `users/steamuser/AppData/Roaming/skyrim-rp-launcher/logs/main.log` in the prefix
- Mod Organizer 2: `Modding/Keizaal/ModOrganizer/logs/` in the prefix
- Steam: `~/.steam/steam/logs/console_log.txt`

## License

[MIT](LICENSE)
