# dotfiles

Arch Linux + Hyprland desktop (i7-13700KF, RTX 4070 Ti, two 1440p iiyama monitors),
also used on a laptop. Catppuccin Mocha everywhere.

- **Fresh install:** follow [install.md](install.md) (disks, Windows dual boot, base system), then run `./bootstrap.sh`.
- **Existing install:** `./bootstrap.sh --only stow` relinks the dotfiles.

## Layout

Each top-level directory is a [GNU Stow](https://www.gnu.org/software/stow/) package that mirrors `$HOME`.
`stow <pkg>` symlinks it into place. `packages/` and `system/` are not stowed.

| Package | What it configures |
| --- | --- |
| `hypr` | Hyprland (Lua config, 0.57+), hypridle, hyprlock, hyprpaper, helper scripts. See [hypr/.config/hypr/README.md](hypr/.config/hypr/README.md) |
| `uwsm` | Session environment (toolkit backends, cursor, NVIDIA, SSH agent) for the uwsm-managed session |
| `waybar` `swaync` `swayosd` `rofi` `wlogout` | Bar, notification center, volume/brightness OSD, launcher, power menu |
| `systemd` | User units the packages do not ship (`swayosd.service`) |
| `ghostty` `tmux` | Terminal; tmux prefix is `Ctrl+A` |
| `zsh` `sh` `starship` | Plain zsh (no framework) with pacman-packaged plugins, `~/.profile` for PATH, starship prompt |
| `nvim` `zed` `ideavim` | Editors |
| `git` | Git config: delta pager, keyring credential storage, rebase on pull |
| `cargo` | mold linker, no debug info for dependencies (smaller `target/`) |
| `mise` | Global node/go/java/gradle/bun versions; Python is handled by `uv` |
| `desktop-theme` | GTK3 (adw-gtk3-dark), Qt5/6 via qt5ct/qt6ct + Kvantum Catppuccin |
| `scripts` | Personal scripts in `~/.local/bin` |
| `packages/` | `pacman.txt` and `aur.txt`, grouped (base, nvidia, desktop, shell, dev, apps, gaming) |
| `system/` | Files for `/etc`: greetd, zram, sysctl, NVIDIA modprobe, mkinitcpio, snapper |

## What gets installed, and why

| Area | Choice |
| --- | --- |
| Disks | btrfs root (zstd compression, snapper snapshots before every pacman transaction, bootable from GRUB) · ext4 games partition · HDD data |
| Boot | GRUB + os-prober (Windows on the other SSD) + grub-btrfs (snapshot menu) |
| Login | greetd + tuigreet → `uwsm start hyprland.desktop` |
| Session | uwsm runs Hyprland as a systemd session. waybar, swaync, swayosd, hypridle, hyprpaper, hyprsunset (night light 21:00–07:00), hyprpolkitagent and cliphist are **systemd user services**, which restart on crash and can be inspected with `systemctl --user status waybar`. nm-applet and blueman start via XDG autostart |
| Swap | zram (half of RAM, max 16 GiB); no hibernation |
| GPU | `nvidia-open` + VA-API (`libva-nvidia-driver`); VRAM preserved across suspend |
| Audio | PipeWire + WirePlumber |
| Shell | zsh + autosuggestions + syntax highlighting + fzf-tab, starship, zoxide (`z`), fzf (`Ctrl+R`/`Ctrl+T`/`Alt+C`), `Esc Esc` adds sudo, eza/bat aliases |
| Dev | rustup, mise, uv, just, Docker, kubectl/k9s. Completions are cached in `~/.cache/zsh` |
| Gaming | Steam, gamemode, MangoHud, gamescope. Games tear in fullscreen (`immediate`) for low latency and block the idle lock |

## Keys and workflows

- [KEYMAP.md](KEYMAP.md): every binding (Hyprland, tmux, zsh, yazi, nvim essentials). In the desktop,
  `Super+F1` shows the live list.
- [WORKFLOWS.md](WORKFLOWS.md): how to use it day to day, including coding, toolchains, screenshots, gaming,
  maintenance, changing the dotfiles and troubleshooting.
