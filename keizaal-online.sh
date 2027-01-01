#!/usr/bin/env bash
# Started by the menu entry: keizaal-online.sh <launcher .exe> [arguments]

# protontricks kills what is still running when its command ends, and the launcher closes before its
# update is installed. "wineserver -w" waits until every Windows program in the prefix has finished.
exec protontricks -c "wine start /wait /unix ${*@Q}; wineserver -w" 489830
