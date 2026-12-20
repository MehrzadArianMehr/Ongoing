#!/bin/bash
set -euo pipefail

if [[ ! -t 0 ]]; then
  echo "Open this launcher from Finder or run it in an interactive Terminal." >&2
  exit 1
fi

package_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
installer="$package_dir/install.sh"
bundle="$package_dir/Insomnia.app"

if [[ ! -f "$installer" || ! -d "$bundle" ]]; then
  echo "Unzip the full download and keep this launcher next to install.sh and Insomnia.app." >&2
  exit 1
fi

format="$(LC_ALL=C /usr/bin/file -b "$bundle/Contents/MacOS/Insomnia")"
edition=()
case "$format" in
  "Mach-O universal binary"*) edition+=(--universal-release) ;;
  "Mach-O 64-bit executable x86_64"*) edition+=(--intel-release) ;;
  "Mach-O 64-bit executable arm64"*) ;;
  *) echo "The Ongoing executable is missing or damaged." >&2; exit 1 ;;
esac
macos_version="$(/usr/bin/sw_vers -productVersion)"
if (( ${macos_version%%.*} < 15 )); then
  echo "Ongoing requires macOS 15 or later." >&2
  exit 1
fi

echo "Ongoing · Render protection for macOS 15 or later"
echo "Download: https://github.com/MehrzadArianMehr/Ongoing/releases"
echo "The app is locally signed and not notarized. The installer asks for your Mac administrator password."
echo "It installs Ongoing in ~/Applications and adds its recovery agent and four pmset permissions."
echo "It replaces Insomniacs if installed; they share one power recovery service."
printf 'Continue with this download? [y/N] '
read -r answer
case "$answer" in
  y|Y|yes|YES) ;;
  *) exit 0 ;;
esac

/bin/bash "$installer" ${edition[@]+"${edition[@]}"} --allow-unverified-origin --app "$bundle"
if ! /usr/bin/open "$HOME/Applications/Insomnia.app"; then
  echo 'Ongoing was installed. If macOS blocked the first launch, check System Settings > Privacy & Security.' >&2
  exit 1
fi
