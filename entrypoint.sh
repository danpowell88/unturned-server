#!/bin/sh
# Install/update the Unturned dedicated server with SteamCMD (anonymous), write Commands.dat, then run it.
set -eu
S=/data/server; SC=/data/steamcmd/steamcmd.sh
mkdir -p /data/home "$S" /data/steamcmd
[ -x "$SC" ] || cp -a /opt/steamcmd/. /data/steamcmd/
V=""; { [ "$VALIDATE" = "1" ] || [ ! -f "$S/ServerHelper.sh" ]; } && V=validate
if [ "$UPDATE" = "1" ] || [ ! -f "$S/ServerHelper.sh" ]; then
  ok=0
  for i in 1 2 3; do
    if "$SC" +force_install_dir "$S" +login anonymous +app_update 1110390 $V +quit; then ok=1; break; fi
    echo "steamcmd attempt $i failed"; sleep 5
  done
  [ "$ok" = 1 ] || [ -f "$S/ServerHelper.sh" ] || exit 1
fi
mkdir -p /data/home/.steam/sdk64 /data/home/.steam/sdk32
ln -sf /data/steamcmd/linux64/steamclient.so /data/home/.steam/sdk64/steamclient.so
ln -sf /data/steamcmd/linux32/steamclient.so /data/home/.steam/sdk32/steamclient.so
# The headless player also looks for steamclient.so next to its plugins.
for d in "$S"/Unturned_Headless_Data/Plugins/x86_64 "$S"/Unturned_Headless_Data/Plugins; do
  [ -d "$d" ] && ln -sf /data/steamcmd/linux64/steamclient.so "$d/steamclient.so" && break
done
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
  [ "$PVE" = "1" ] && echo "PvE"
  [ -n "$WELCOME" ] && echo "Welcome $WELCOME"
  [ -n "$GSLT" ] && echo "GSLT $GSLT"
  echo "# your commands"
  [ -n "$OWN" ] && printf '%s\n' "$OWN"
} > "$F.tmp" && mv "$F.tmp" "$F"
chmod 600 "$F"
cd "$S"
# shellcheck disable=SC2086
exec ./ServerHelper.sh +InternetServer/"$SERVER_ID" $EXTRA_ARGS
