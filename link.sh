#!/usr/bin/env bash
# Link the configs into $HOME. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"

source install/helpers.sh
source install/stow.sh
source install/vscodium.sh
source install/firefox.sh
source install/herdr.sh
source install/newsboat.sh
source install/fonts.sh
source install/session.sh
source install/syncdrive.sh
source install/syncthing.sh
source install/syncserver.sh
source install/scripts.sh
