#!/usr/bin/env bash
# Set up a new machine: install packages, then link the configs.
set -euo pipefail
cd "$(dirname "$0")"

source install/prerequisites.sh
source install/hyprland.sh
source install/homebrew.sh
./link.sh

cat install/next-steps.txt
