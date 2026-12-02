#!/bin/bash
# Post-install setup for this Arch + Hyprland machine. Run as your user (not root)
# from the repo root after the first boot (install.md step 9). Safe to re-run.
#
#   ./bootstrap.sh                 everything
#   ./bootstrap.sh --skip gaming   leave out package groups (repeatable)
#   ./bootstrap.sh --only stow     run a single step: packages|aur|stow|system|services|desktop
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
DOTFILES=$PWD

STOW_PACKAGES=(cargo desktop-theme ghostty git hypr ideavim mise nvim rofi scripts sh starship swaync swayosd systemd tmux uwsm waybar wlogout zed zsh)
SYSTEM_SERVICES=(NetworkManager bluetooth greetd docker fstrim.timer paccache.timer
    snapper-timeline.timer snapper-cleanup.timer grub-btrfsd btrfs-scrub@-.timer
    nvidia-suspend nvidia-resume swayosd-libinput-backend)
USER_SERVICES=(waybar swaync swayosd hypridle hyprpaper hyprsunset hyprpolkitagent cliphist ssh-agent.socket)

skip=() only=
while (($#)); do
    case $1 in
        --skip) skip+=("$2"); shift 2 ;;
        --only) only=$2; shift 2 ;;
        -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
        *) echo "Unknown argument: $1" >&2; exit 2 ;;
    esac
done
[[ $EUID -ne 0 ]] || { echo "Run as your user; sudo is used where needed." >&2; exit 1; }

step() { [[ -z $only || $only == "$1" ]]; }
log() { printf '\n\e[1;35m==> %s\e[0m\n' "$*"; }

# Print the package names of a list file, minus skipped groups.
packages_from() {
    local group=
    while IFS= read -r line; do
        if [[ $line =~ ^#\ group:\ ([a-z]+) ]]; then group=${BASH_REMATCH[1]}; continue; fi
        line=${line%%#*}
        [[ -n ${line// } ]] || continue
        [[ " ${skip[*]} " == *" $group "* ]] && continue
        printf '%s\n' $line
    done < "$1"
}

if step packages; then
    log "pacman.conf: colour, parallel downloads, multilib"
    sudo sed -i -e 's/^#Color/Color/' -e 's/^#\?ParallelDownloads.*/ParallelDownloads = 10/' /etc/pacman.conf
    sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
    log "Official packages"
    mapfile -t pkgs < <(packages_from packages/pacman.txt)
    sudo pacman -Syu --needed --noconfirm "${pkgs[@]}"
fi

if step aur; then
    if ! command -v paru >/dev/null; then
        log "Bootstrapping paru"
        tmp=$(mktemp -d)
        git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin"
        (cd "$tmp/paru-bin" && makepkg -si --noconfirm)
        rm -rf "$tmp"
    fi
    log "AUR packages"
    mapfile -t pkgs < <(packages_from packages/aur.txt)
    paru -S --needed --noconfirm "${pkgs[@]}"
fi

if step stow; then
    log "Linking dotfiles with stow"
    # Move aside files a fresh install creates that would block stow.
    for f in ~/.zshrc ~/.zprofile ~/.zshenv ~/.profile ~/.gitconfig; do
        [[ -e $f && ! -L $f ]] && mv -v "$f" "$f.pre-dotfiles"
    done
    # Real directories, so stow links files into them instead of replacing the whole
    # directory with a symlink (systemctl --user enable writes *.wants links in here).
    mkdir -p ~/.config/systemd/user ~/.local/bin ~/.local/share/applications ~/.cargo
    stow --dir "$DOTFILES" --target "$HOME" --restow "${STOW_PACKAGES[@]}"
fi

if step system; then
    log "Installing system files from system/etc"
    while IFS= read -r -d '' src; do
        dst=/${src#system/}
        if [[ -e $dst ]] && ! sudo cmp -s "$src" "$dst"; then sudo cp -v "$dst" "$dst.pre-dotfiles"; fi
        sudo install -Dm644 "$src" "$dst"
    done < <(find system/etc -type f -print0)
    sudo sysctl --system >/dev/null
    log "Regenerating initramfs and GRUB menu"
    sudo mkinitcpio -P
    sudo grub-mkconfig -o /boot/grub/grub.cfg
fi

if step services; then
    log "System services"
    for unit in "${SYSTEM_SERVICES[@]}"; do sudo systemctl enable "$unit" || echo "  (skipped $unit)"; done
    sudo usermod -aG docker,wireshark "$USER"
    log "User services (start with the uwsm session)"
    systemctl --user enable "${USER_SERVICES[@]}"
fi

if step desktop; then
    log "Shell, GTK theme, user dirs, toolchains"
    [[ $(getent passwd "$USER" | cut -d: -f7) == */zsh ]] || chsh -s /usr/bin/zsh
    xdg-user-dirs-update
    gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark
    gsettings set org.gnome.desktop.interface color-scheme prefer-dark
    gsettings set org.gnome.desktop.interface icon-theme Flat-Remix-Blue-Dark
    gsettings set org.gnome.desktop.interface cursor-theme Bibata-Modern-Ice
    gsettings set org.gnome.desktop.interface cursor-size 24
    gsettings set org.gnome.desktop.interface font-name 'Fira Code Semi-Bold 11'
    gsettings set org.gnome.desktop.interface monospace-font-name 'JetBrainsMono Nerd Font 11'
    command -v rustup >/dev/null && rustup default stable
    command -v mise >/dev/null && mise install --yes
    xdg-mime default thunar.desktop inode/directory
    xdg-settings set default-web-browser google-chrome.desktop || true
fi

log "Done. Reboot, log in through tuigreet, then run: hypr/.config/hypr/scripts/check_config.sh"
