#!/bin/sh
# Install/update the Unturned dedicated server with SteamCMD (anonymous), write Commands.dat, then run it.
set -eu
S=/data/server; SC=/data/steamcmd/steamcmd.sh
mkdir -p /data/home "$S" /data/steamcmd
[ -x "$SC" ] || cp -a /opt/steamcmd/. /data/steamcmd/
# (older image versions replaced the shipped Plugins/steamclient.so with a symlink - validate restores it)
V=""; { [ "$VALIDATE" = "1" ] || [ ! -f "$S/ServerHelper.sh" ] || [ -L "$S/Unturned_Headless_Data/Plugins/steamclient.so" ]; } && V=validate
[ -L "$S/Unturned_Headless_Data/Plugins/steamclient.so" ] && rm -f "$S/Unturned_Headless_Data/Plugins/steamclient.so"
if [ "$UPDATE" = "1" ] || [ ! -f "$S/ServerHelper.sh" ]; then
  ok=0
  for i in 1 2 3; do
    if "$SC" +force_install_dir "$S" +login anonymous +app_update 1110390 $V +quit; then ok=1; break; fi
    echo "steamcmd attempt $i failed"; sleep 5
  done
  [ "$ok" = 1 ] || [ -f "$S/ServerHelper.sh" ] || exit 1
fi
# Commands.dat: the managed lines below are rewritten from the environment on every start;
# add your own commands under "# your commands" and they are kept.
C="$S/Servers/$SERVER_ID/Server"; mkdir -p "$C"; F="$C/Commands.dat"
OWN=""; [ -f "$F" ] && OWN=$(sed -n '/^# your commands/,$p' "$F" | tail -n +2)
{
  echo "# managed by the container (from template variables) - edits here are overwritten"
  echo "Name $NAME"
  echo "Port $PORT"
  echo "MaxPlayers $MAXPLAYERS"
  echo "Map $MAP"
  echo "Perspective $PERSPECTIVE"
  echo "Mode $MODE"
  if [ "$PVE" = "1" ]; then echo "PvE"; fi
  if [ -n "$WELCOME" ]; then echo "Welcome $WELCOME"; fi
  if [ -n "$GSLT" ]; then echo "GSLT $GSLT"; fi
  echo "# your commands"
  if [ -n "$OWN" ]; then printf '%s\n' "$OWN"; fi
} > "$F.tmp" && mv "$F.tmp" "$F"
chmod 600 "$F"
cd "$S"
# shellcheck disable=SC2086
# ServerHelper.sh sets LD_LIBRARY_PATH for the shipped linux64/steamclient.so; -logfile 2>&1 sends the log to stdout.
exec ./ServerHelper.sh -logfile 2>&1 +InternetServer/"$SERVER_ID" $EXTRA_ARGS
