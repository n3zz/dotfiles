#!/bin/sh
# Toggle a recording of the focused monitor. Press once to start, again to stop.
PIDFILE="$XDG_RUNTIME_DIR/screen-record.pid"

# Already recording? Stop it.
if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
  kill -INT "$(cat "$PIDFILE")" # SIGINT = stop and finish writing the file properly
  rm -f "$PIDFILE"
  notify-send -a Recorder "Recording saved" "~/Videos/Recordings"
  exit 0
fi

# Otherwise start one
mkdir -p "$HOME/Videos/Recordings"
MON=$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')
OUT="$HOME/Videos/Recordings/$(date +%Y-%m-%d_%H-%M-%S).mp4"
gpu-screen-recorder -w "$MON" -f 60 -a default_output -o "$OUT" &
echo $! >"$PIDFILE"
notify-send -a Recorder "Recording started" "$MON · press the bind again to stop"
