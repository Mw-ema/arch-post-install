# Arch Linux AwesomeWM Post-Installation Setup

A post-installation automation script for **Arch Linux** that installs and configures an AwesomeWM desktop environment using [saimoomedits/dotfiles](https://github.com/saimoomedits/dotfiles).

The goal is to make setting up a fresh Arch Linux installation faster, easier and more convenient.

## ✨ Features

- **Window Manager:** AwesomeWM
- **Compositor:** Picom
- **Application Launcher:** Rofi
- **Terminal:** Kitty
- **Shell:** Fish
- **Login Manager:** Not currently included
- **Audio:** PipeWire, WirePlumber and Pavucontrol
- **Networking:** NetworkManager
- **Bluetooth:** BlueZ and Blueman
- **File Manager:** Thunar
- **Fonts:** JetBrains Mono Nerd Font and Noto Fonts
- **Theming:** Kvantum, LXAppearance, Qt5ct and Qt6ct
- **Utilities:** Flameshot, Brightnessctl and Playerctl
- **AUR Helper:** yay

## 📋 Requirements

Before running the installer, make sure you have:

- A working Arch Linux installation.
- An internet connection.
- A normal user account with sudo privileges.
- Git installed or available for installation.

## 🚀 Installation

### 1. Clone the repository

```bash
git clone https://github.com/Mw-ema/arch-post-install.git
cd arch-post-install
```

### 2. Make the installer executable

```bash
chmod +x post-install.sh
```

### 3. Run the installer

```bash
sudo ./post-install.sh
```

The installer will update your system, install the required packages, enable system services, install yay, clone the dotfiles and deploy the configurations.

### Alternative: Run directly

```bash
curl -fsSL https://raw.githubusercontent.com/Mw-ema/arch-post-install/main/post-install.sh | sudo bash
```

## ⚙️ Customization

You can customize the installer by editing `post-install.sh`.

### Change the dotfiles repository

```bash
DOTFILES_REPO="https://github.com/saimoomedits/dotfiles.git"
```

### Add AUR packages

Find the `AUR_PACKAGES` array and add your preferred packages:

```bash
AUR_PACKAGES=(
    brave-bin
    visual-studio-code-bin
    vesktop
)
```

## 📁 Repository Structure

```text
arch-post-install/
├── post-install.sh
├── push-to-git.sh
├── README.md
└── LICENSE
```

## 🖥️ After Installation

1. Reboot your computer.
2. Select AwesomeWM from your login manager if one is installed.
3. Log in and start customizing your desktop.

**Note:** This installer does not currently install a display manager. You must configure a login manager or start AwesomeWM manually.

## 🔄 Updating

To update the installer repository:

```bash
git pull
```

To update the installed system:

```bash
sudo pacman -Syu
```

## 🤝 Contributing

Contributions, suggestions and improvements are welcome!

1. Fork this repository.
2. Create a new branch.
3. Make your changes.
4. Submit a pull request.

## ⚠️ Disclaimer

This script modifies your Arch Linux system, installs packages, enables services and creates configuration symlinks.

Review the script before running it. Existing configuration files may be backed up automatically, but always keep your own backups.

Use at your own risk.

## 📜 License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.

---

**Made with ❤️ for the Arch Linux community.** 🐧
