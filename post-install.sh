#!/usr/bin/env bash
# Post-install setup for Arch Linux + AwesomeWM (saimoo dotfiles).
# Run from your normal user account with:
#   curl -fsSL https://raw.githubusercontent.com/USERNAME/REPO/main/post-install.sh | sudo bash

set -Eeuo pipefail

DOTFILES_REPO="https://github.com/saimoomedits/dotfiles.git"
TARGET_USER="${SUDO_USER:-}"

log()   { printf '\033[1;32m[+]\033[0m %s\n' "$*"; }
warn()  { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
error() { printf '\033[1;31m[-]\033[0m %s\n' "$*" >&2; }
die()   { error "$*"; exit 1; }

[[ "${EUID}" -eq 0 ]] || die "Run with sudo, e.g. sudo bash post-install.sh"
[[ -n "$TARGET_USER" && "$TARGET_USER" != "root" ]] || die "Run this from your normal user account using sudo."
id "$TARGET_USER" >/dev/null 2>&1 || die "Could not find target user: $TARGET_USER"

TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
[[ -n "$TARGET_HOME" && -d "$TARGET_HOME" ]] || die "Could not find home directory for $TARGET_USER."

DOTFILES_DIR="$TARGET_HOME/.local/share/dotfiles"

PACKAGES=(
    awesome picom rofi kitty fish polkit-gnome
    pipewire pipewire-pulse wireplumber pavucontrol
    networkmanager network-manager-applet
    bluez bluez-utils blueman
    ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
    brightnessctl playerctl flameshot
    thunar thunar-archive-plugin file-roller gvfs gvfs-mtp
    lxappearance qt5ct qt6ct kvantum
    base-devel git
)

# Add AUR package names here if you want yay to install them.
AUR_PACKAGES=(
    # brave-bin
    # visual-studio-code-bin
    # vesktop
)

run_user() {
    sudo -u "$TARGET_USER" -H bash -c "$*"
}

backup_destination() {
    local destination="$1"
    if [[ -e "$destination" || -L "$destination" ]]; then
        local backup="${destination}.backup-$(date +%Y%m%d-%H%M%S)"
        log "Backing up existing $(basename "$destination") to $backup"
        mv "$destination" "$backup"
    fi
}

link_config() {
    local source="$1" destination="$2"
    [[ -e "$source" ]] || return 0
    run_user "mkdir -p \"$(dirname "$destination")\""
    if [[ -L "$destination" && "$(readlink -f "$destination" 2>/dev/null || true)" == "$(readlink -f "$source")" ]]; then
        return 0
    fi
    backup_destination "$destination"
    run_user "ln -s \"$source\" \"$destination\""
}

deploy_configs() {
    local src="$DOTFILES_DIR"
    local dst="$TARGET_HOME/.config"
    run_user "mkdir -p \"$dst\""

    # Prefer top-level folders; fall back to folders inside .config.
    local name source
    for name in awesome picom rofi kitty fish thunar gtk-3.0 gtk-4.0; do
        source=""
        if [[ -e "$src/$name" ]]; then
            source="$src/$name"
        elif [[ -e "$src/.config/$name" ]]; then
            source="$src/.config/$name"
        fi
        [[ -n "$source" ]] && link_config "$source" "$dst/$name"
    done

    # Deploy any additional .config directories supplied by the repository.
    if [[ -d "$src/.config" ]]; then
        for source in "$src"/.config/*; do
            [[ -d "$source" ]] || continue
            name="$(basename "$source")"
            case "$name" in
                awesome|picom|rofi|kitty|fish|thunar|gtk-3.0|gtk-4.0) continue ;;
            esac
            link_config "$source" "$dst/$name"
        done
    fi

    if [[ -d "$src/scripts" ]]; then
        link_config "$src/scripts" "$TARGET_HOME/.local/bin/scripts"
    fi

    local wallpaper_source=""
    [[ -d "$src/wallpapers" ]] && wallpaper_source="$src/wallpapers"
    [[ -z "$wallpaper_source" && -d "$src/wallpaper" ]] && wallpaper_source="$src/wallpaper"
    if [[ -n "$wallpaper_source" ]]; then
        run_user "mkdir -p \"$TARGET_HOME/Pictures\""
        link_config "$wallpaper_source" "$TARGET_HOME/Pictures/wallpapers"
    fi

    # Link top-level dotfiles, excluding repository metadata.
    for source in "$src"/.[!.]* "$src"/..?*; do
        [[ -f "$source" ]] || continue
        name="$(basename "$source")"
        [[ "$name" == ".git" ]] && continue
        link_config "$source" "$TARGET_HOME/$name"
    done
}

setup_theme_env() {
    local env_file="$TARGET_HOME/.config/environment.d/theme.conf"
    run_user "mkdir -p \"$TARGET_HOME/.config/environment.d\""
    backup_destination "$env_file"
    cat > "$env_file" <<'ENVEOF'
GTK_THEME=Adwaita:dark
QT_QPA_PLATFORMTHEME=qt5ct
QT_STYLE_OVERRIDE=kvantum
XCURSOR_THEME=Adwaita
XCURSOR_SIZE=24
ENVEOF
    chown "$TARGET_USER":"$(id -gn "$TARGET_USER")" "$env_file"
}

main() {
    log "Starting setup for user: $TARGET_USER"
    log "Updating system and installing official packages..."
    pacman -Syu --needed --noconfirm "${PACKAGES[@]}"

    log "Enabling system services..."
    systemctl enable --now NetworkManager bluetooth fstrim.timer

    if ! command -v yay >/dev/null 2>&1; then
        log "Installing yay from the AUR..."
        run_user "cd /tmp && rm -rf yay && git clone https://aur.archlinux.org/yay.git && cd yay && makepkg -si --noconfirm"
    fi

    if ((${#AUR_PACKAGES[@]} > 0)); then
        log "Installing optional AUR packages..."
        run_user "yay -S --needed --noconfirm ${AUR_PACKAGES[*]}"
    fi

    log "Cloning or updating dotfiles..."
    run_user "mkdir -p \"$(dirname "$DOTFILES_DIR")\""
    if [[ -d "$DOTFILES_DIR/.git" ]]; then
        run_user "git -C \"$DOTFILES_DIR\" pull --ff-only"
    else
        [[ ! -e "$DOTFILES_DIR" ]] || die "$DOTFILES_DIR exists but is not a Git repository; move it aside and rerun."
        run_user "git clone \"$DOTFILES_REPO\" \"$DOTFILES_DIR\""
    fi

    log "Deploying dotfiles..."
    deploy_configs

    log "Setting Fish as the default shell..."
    grep -qxF /usr/bin/fish /etc/shells || echo /usr/bin/fish >> /etc/shells
    chsh -s /usr/bin/fish "$TARGET_USER"

    log "Writing theme environment settings..."
    setup_theme_env

    log "Setup finished. Log out, then choose AwesomeWM from your login screen."
    warn "No display manager was installed or enabled by this script."
}

main "$@"
