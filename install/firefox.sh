# Link user.js and the custom shortcuts into the default, personal and work Firefox profiles, creating any that are missing.

# find_profile <name> <data folder>...
find_profile() {
  local name=$1 root path
  shift
  for root in "$@"; do
    [[ -f $root/profiles.ini ]] || continue
    # Profiles are blank-line separated blocks of Name=, Path= and so on.
    path=$(awk -v RS= -v name="Name=$name" 'index("\n" $0 "\n", "\n" name "\n")' "$root/profiles.ini" | sed -n 's/^Path=//p')
    [[ -n $path ]] || continue
    [[ $path == /* ]] || path=$root/$path
    echo "$path"
    return
  done
}

# link_profiles <firefox command> <data folder>...
link_profiles() {
  local firefox=$1 name profile
  shift
  for name in default personal work; do
    profile=$(find_profile "$name" "$@")
    if [[ -z $profile ]]; then
      $firefox --headless -CreateProfile "$name" >/dev/null 2>&1 || true
      profile=$(find_profile "$name" "$@")
    fi

    if [[ -n $profile ]]; then
      link firefox/user.js "$profile/user.js"
      link firefox/customKeys.json "$profile/customKeys.json"
    else
      echo "Could not create the Firefox profile '$name', skipping" >&2
    fi
  done
}

mac_firefox=/Applications/Firefox.app/Contents/MacOS/firefox
if [[ -x $mac_firefox ]]; then
  link_profiles "$mac_firefox" "$HOME/Library/Application Support/Firefox"
elif has firefox; then
  link_profiles firefox "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox" "$HOME/snap/firefox/common/.mozilla/firefox"
fi

flatpak_data="$HOME/.var/app/org.mozilla.firefox"
if [[ -d $flatpak_data ]]; then
  link_profiles "flatpak run org.mozilla.firefox" "$flatpak_data/config/mozilla/firefox" "$flatpak_data/.mozilla/firefox"
fi
