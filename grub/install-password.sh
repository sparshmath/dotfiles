#!/bin/sh
# Run with sudo. "sudo ./install-password.sh remove" undoes it.
set -eu
[ "$(id -u)" = 0 ] || { echo "run with sudo" >&2; exit 1; }
conf=/etc/plymouth/plymouthd.conf
dest=/etc/plymouth/themes/minimal
if [ "${1:-}" = remove ]; then
    [ -f "$conf.orig" ] && mv "$conf.orig" "$conf"
    rm -rf /etc/plymouth/themes
    rpm-ostree initramfs-etc --untrack=/etc/plymouth
    echo "Removed. Reboot to apply."; exit 0
fi
[ -f "$conf.orig" ] || cp "$conf" "$conf.orig"
rm -rf "$dest"; mkdir -p "$dest"
cp "$(dirname "$0")"/plymouth/* "$dest"/
printf '[Daemon]\nTheme=minimal\nThemeDir=/etc/plymouth/themes\n' > "$conf"
command -v restorecon >/dev/null && restorecon -R /etc/plymouth
if rpm-ostree status | grep -q 'InitramfsEtc:.*/etc/plymouth'; then
    rpm-ostree initramfs-etc --force-sync
else
    rpm-ostree initramfs-etc --track=/etc/plymouth
fi
echo "Password theme installed. Reboot to see it."
