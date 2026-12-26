#!/usr/bin/env bash
# taskbar-click.sh <window address> <mouse button>
sel="address:0x${1#0x}"
case "$2" in
  1) hyprctl dispatch "hl.dsp.focus({ window = \"$sel\" })" ;;
  2) hyprctl dispatch "hl.dsp.window.close({ window = \"$sel\" })" ;;
esac
