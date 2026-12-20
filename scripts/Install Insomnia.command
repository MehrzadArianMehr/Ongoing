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

echo "Insomnia Universal Edition · Intel and Apple Silicon · macOS 15 or later"
echo "Download: https://github.com/MehrzadArianMehr/Insomnia/releases"
echo "The app is locally signed and not notarized. The installer asks for your Mac administrator password."
echo "It installs Insomnia in ~/Applications and adds its recovery agent and four pmset permissions."
printf 'Continue with this download? [y/N] '
read -r answer
case "$answer" in
  y|Y|yes|YES) ;;
  *) exit 0 ;;
esac

/bin/bash "$installer" --universal-release --allow-unverified-origin --app "$bundle"
if ! /usr/bin/open "$HOME/Applications/Insomnia.app"; then
  echo 'Insomnia was installed. If macOS blocked the first launch, check System Settings > Privacy & Security.' >&2
  exit 1
fi
