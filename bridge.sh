#!/bin/bash
# Prayer Pendant bridge: when anyone taps "I'm Praying" in the app (anywhere in the world),
# this lights the prayer box plugged into this Mac by USB.
# Run:  bash ~/PrayerPendant/bridge/pendant-bridge.sh     (leave the Terminal window open; Ctrl-C to stop)
TOPIC="prayerpendant-a6ce0259d2e2"
caffeinate -dimsu -w $$ &   # keep the Mac awake while the bridge runs
while true; do
  PORT=$(ls /dev/cu.usbmodem* 2>/dev/null | head -1)
  if [ -z "$PORT" ]; then echo "$(date '+%H:%M:%S')  Waiting for the prayer box on USB..."; sleep 3; continue; fi
  stty -f "$PORT" 115200 2>/dev/null
  exec 3<>"$PORT"
  echo "$(date '+%H:%M:%S')  Connected to prayer box on $PORT. Listening for prayers..."
  printf 'PRAY\n' >&3; echo "$(date '+%H:%M:%S')  Test glow sent."
  curl -sN --max-time 3600 "https://ntfy.sh/$TOPIC/raw" | while IFS= read -r msg; do
    [ -z "$msg" ] && continue
    [ -e "$PORT" ] || break
    printf 'PRAY\n' >&3
    echo "$(date '+%H:%M:%S')  🙏 $msg  -> pendant glowing"
  done
  exec 3>&-
  sleep 2
done
