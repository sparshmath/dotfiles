#!/bin/sh
# Run with sudo. "sudo ./install.sh remove" undoes it.
set -eu
cfg=/boot/grub2/user.cfg
dest=/boot/grub2/themes/waves
[ "$(id -u)" = 0 ] || { echo "run with sudo" >&2; exit 1; }
# /boot is mounted read-only; unlock it for this run only
if findmnt -no OPTIONS /boot | grep -qE "(^|,)ro(,|$)"; then
    mount -o remount,rw /boot
    trap "sync; mount -o remount,ro /boot" EXIT
fi
touch "$cfg"
sed -i '/^# >>> waves theme/,/^# <<< waves theme/d' "$cfg"
if [ "${1:-}" = remove ]; then rm -rf "$dest"; echo "Theme removed."; exit 0; fi
rm -rf "$dest"; mkdir -p "$dest"
cp "$(dirname "$0")"/theme/* "$dest"/
cat >> "$cfg" <<'CFG'
# >>> waves theme
insmod all_video
insmod gfxterm
insmod gfxmenu
insmod png
loadfont unicode
loadfont $prefix/themes/waves/inter-24.pf2
set gfxmode=1920x1080,auto
terminal_output gfxterm
set theme=$prefix/themes/waves/theme.txt
export theme
set color_normal=dark-gray/black
set timeout=5
# <<< waves theme
CFG
echo "Theme installed. Reboot to see it."
