#!/usr/bin/env bash
# Music picker → insert next in MPD queue and play

BASE="/mnt/workstations/music"

[ -d "$BASE" ] || {
  notify-send "⚠ Music picker" "$BASE not mounted"
  exit 1
}

file=$(fd -e flac -e mp3 -e m4a -e opus -t f . "$BASE" |
  sort |
  sed "s|^$BASE/||" |
  rofi -dmenu -theme findmusic.rasi -i -l 1) || exit 0

[ -z "$file" ] && exit 0

notify-send "🎶 Playing" "$file"
mpc insert "$file" && mpc next >/dev/null && mpc play >/dev/null
