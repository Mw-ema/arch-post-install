#!/usr/bin/env bash
# Create a GitHub repository and push post-install.sh.
# Usage: ./push-to-git.sh GITHUB_USERNAME [REPO_NAME] [DESCRIPTION]

set -Eeuo pipefail

GITHUB_USER="${1:-}"
REPO_NAME="${2:-arch-post-install}"
DESCRIPTION="${3:-Post-install script for Arch Linux + AwesomeWM (saimoo dotfiles)}"

if [[ -z "$GITHUB_USER" ]]; then
    echo "Usage: $0 GITHUB_USERNAME [REPO_NAME] [DESCRIPTION]"
    exit 1
fi

command -v gh >/dev/null 2>&1 || {
    echo "GitHub CLI is missing. Install it with: sudo pacman -S github-cli"
    exit 1
}
command -v git >/dev/null 2>&1 || {
    echo "Git is missing. Install it with: sudo pacman -S git"
    exit 1
}

gh auth status >/dev/null 2>&1 || {
    echo "You are not logged in to GitHub. Run: gh auth login"
    exit 1
}

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
POST_INSTALL="$SCRIPT_DIR/post-install.sh"
[[ -f "$POST_INSTALL" ]] || {
    echo "post-install.sh was not found beside this script."
    exit 1
}

WORKDIR="$(mktemp -d)"
cleanup() { rm -rf "$WORKDIR"; }
trap cleanup EXIT

cp "$POST_INSTALL" "$WORKDIR/post-install.sh"
chmod +x "$WORKDIR/post-install.sh"
cd "$WORKDIR"

git init
git branch -M main

GH_LOGIN="$(gh api user --jq .login)"
GH_EMAIL="$(gh api user --jq '.email // empty')"
if [[ -z "$GH_EMAIL" ]]; then
    GH_EMAIL="${GH_LOGIN}@users.noreply.github.com"
fi
git config user.name "$GH_LOGIN"
git config user.email "$GH_EMAIL"

cat > README.md <<EOF
# ${REPO_NAME}

${DESCRIPTION}

## Usage

Run this from your normal user account on a fresh Arch Linux installation:

\`\`\`bash
curl -fsSL https://raw.githubusercontent.com/${GITHUB_USER}/${REPO_NAME}/main/post-install.sh | sudo bash
\`\`\`

Or clone and run locally:

\`\`\`bash
git clone https://github.com/${GITHUB_USER}/${REPO_NAME}.git
cd ${REPO_NAME}
sudo bash post-install.sh
\`\`\`

## What it installs

- **Window manager and compositor:** AwesomeWM, picom, rofi
- **Terminal and shell:** Kitty and Fish
- **Audio:** PipeWire, WirePlumber and Pavucontrol
- **Network and Bluetooth:** NetworkManager, BlueZ and Blueman
- **File manager:** Thunar and GVFS
- **Theming:** LXAppearance, qt5ct, qt6ct and Kvantum
- **Fonts:** JetBrains Mono Nerd Font and Noto fonts
- **Utilities:** brightnessctl, playerctl and Flameshot
- **AUR helper:** yay

## Notes

- Run the installer from your normal user account using \`sudo\`; do not log in as root first.
- Existing configuration files are backed up before symlinks are created.
- The script does not install or enable a display manager.
- Review \`post-install.sh\` before running it and customize the package arrays as needed.

## Dotfiles

The installer uses [saimoomedits/dotfiles](https://github.com/saimoomedits/dotfiles).
EOF

cat > LICENSE <<EOF
MIT License

Copyright (c) $(date +%Y) ${GITHUB_USER}

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
EOF

git add .
git commit -m "Initial commit: Arch AwesomeWM post-install script"

echo "Creating GitHub repository ${GITHUB_USER}/${REPO_NAME} and pushing..."
gh repo create "${GITHUB_USER}/${REPO_NAME}" \
    --public \
    --description "$DESCRIPTION" \
    --source=. \
    --push \
    --remote=origin

echo
echo "Repository created: https://github.com/${GITHUB_USER}/${REPO_NAME}"
echo "Installer command:"
echo "curl -fsSL https://raw.githubusercontent.com/${GITHUB_USER}/${REPO_NAME}/main/post-install.sh | sudo bash"
