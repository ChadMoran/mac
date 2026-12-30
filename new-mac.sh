#!/bin/bash
# Launcher for a new Mac. A copy of this file is public; it must never contain anything private.
# It installs Homebrew and Bitwarden, signs in to GitHub, fetches the private dotfiles and hands over to them.
set -euo pipefail

main() {
  local dir="$HOME/Work/dotfiles"
  if [ ! -x /opt/homebrew/bin/brew ]; then
    echo 'Installing Homebrew. Type your Mac password when asked, then press Enter to go on.'
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  fi
  eval "$(/opt/homebrew/bin/brew shellenv bash)"
  if [ ! -d /Applications/Bitwarden.app ]; then
    brew install --cask bitwarden
    open -a Bitwarden
    read -rp 'Sign in to Bitwarden, which has your GitHub password. Then press Enter here. '
  fi
  command -v gh >/dev/null || brew install gh
  gh auth status --hostname github.com >/dev/null 2>&1 ||
    gh auth login --hostname github.com --git-protocol https --web --scopes admin:public_key,admin:ssh_signing_key
  if [ -d "$dir/.git" ]; then
    git -C "$dir" pull --ff-only
  else
    gh repo clone ChadMoran/dotfiles "$dir"
  fi
  exec "$dir/install.sh" new
}
main
