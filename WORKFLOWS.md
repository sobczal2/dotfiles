# Recommended workflows

How the pieces of this setup are meant to be used together. Keys are in [KEYMAP.md](KEYMAP.md).

## Daily coding

1. **Log in.** Workspace 1 opens a fullscreen terminal attached to tmux session `main`. That session
   outlives its window, so closing the terminal loses nothing: `Super+1` (or
   `tmux new -A -s main` in any terminal) brings it back. Logging out ends it.
2. **One tmux window per project or task** (`Ctrl+A c`, rename with `Ctrl+A ,`). Switch with
   `Alt+1…9`. Inside a window, split for editor + runner (`Ctrl+A |`), move with `Alt+arrows`, and
   use `Ctrl+A z` to zoom one pane.
3. **Jump to a project** with `z <name>` (zoxide learns where you go), browse with `y` (yazi),
   and open files in nvim with `Space+ff` / `Space+fg`.
4. **Quick commands:** `Super+Shift+Return` gives a terminal over everything (tmux session
   `scratch`). Run the command, hide it with the same key, and the output is still there next time.
5. **Docs and browser** live on the right monitor (`Super+6`), so code stays on the left.
   Picture-in-picture video floats and pins itself in the corner.
6. **Copying things around:** take whatever you need, then `Super+C` brings back anything you
   copied earlier today.

## Per-project toolchains

Nothing is installed globally per project. Each repo declares what it needs, and the tools
switch automatically when you `cd` in.

| Language | Do this once per project | Then |
| --- | --- | --- |
| Node / Go / Java / Gradle / Bun | `mise use node@22` (writes `mise.toml`) | the right version is active inside the folder |
| Python | `uv init` / `uv add <pkg>` | `uv run <script>`; no venvs to activate |
| Rust | `rustup` toolchain, or `rust-toolchain.toml` in the repo | `cargo` as usual |
| .NET | system `dotnet-sdk` | `dotnet` as usual |
| Project env vars | `.envrc` + `direnv allow` | loaded on `cd`, unloaded on leave |

`.nvmrc`, `.go-version` and `.java-version` files are honoured too.

**Task runner:** put the commands a project needs into a `justfile` and run `just` to see them:

```just
# justfile
dev:
    watchexec -e rs -r cargo run
test *args:
    cargo test {{args}}
fmt:
    cargo fmt && cargo clippy --fix --allow-dirty
```

Keep `make` for things that actually build files from other files.

## Rust specifics

- Linking uses **mold**, and dependencies are built without debug info (`~/.cargo/config.toml`),
  so incremental builds are fast and `target/` stays smaller. Your own crates keep full debug
  info, so breakpoints in nvim (`Space+Db`, `F5`) work.
- `watchexec -e rs -r cargo run` reruns on save.
- **Disk:** run `cargo sweep --time 14 -r ~/Dev` monthly to delete build artifacts older than 14
  days in every project. `du -sh ~/Dev/*/target` shows which projects are heavy.

## Notes, research, writing

- Obsidian for notes, Zotero for papers. `obsidian-sync push|pull` syncs the vault with Google Drive
  through rclone and asks before overwriting.
- Typst for documents (`typst watch doc.typ`, with the PDF open in zathura, which reloads on change).

## Screenshots and sharing

- Quick: `Super+Shift+S`, then paste. The file is also in `~/Pictures/Screenshots`.
- To point at something: `Super+Shift+A`, draw an arrow or box, blur anything secret, press Enter.
- Colors from a design: `Super+Shift+C`, then paste the hex.

## Focus and media

- **Meetings or deep work:** `Super+Shift+N` turns on do-not-disturb. Notifications still collect
  in the center (`Super+N`) and the bell turns orange when something arrived.
- **Music:** `Super+Shift+M` shows Spotify. The media keys and the waybar music module work from anywhere.
- **Audio routing** (headset vs speakers, per-app volume): `Super+Shift+V`.
- **Evenings:** night light switches on at 21:00. `Super+F2` overrides it, e.g. for color work.
- Fullscreen video or games keep the screen awake; otherwise it locks after 10 minutes.

## Gaming

- Install games to the library on `/mnt/games` (Steam → Settings → Storage).
- Launch options for Proton games: `gamemoderun mangohud %command%`. gamemode raises CPU
  priority and MangoHud shows FPS and frame times (right `Shift+F12` toggles it).
- Games land on workspace 5 (left, 240 Hz) and run with tearing allowed for the lowest input lag.
  VRR is on for fullscreen windows. If a game stutters, try `gamescope -f -r 240 -- %command%`.
- Boot into Windows from GRUB only for games whose anti-cheat blocks Proton.

## Keeping the system healthy

| How often | Command | Why |
| --- | --- | --- |
| Weekly | `paru` | Update everything (repos + AUR). snapper takes a before/after snapshot of each update |
| After updates | `pacdiff` | Merge `.pacnew` config files pacman left behind |
| After updates | `systemctl --failed; systemctl --user --failed` | Anything broken? |
| Monthly | `cargo sweep --time 14 -r ~/Dev`, `docker system prune` | Reclaim disk |
| Monthly | `sudo btrfs filesystem usage /` | Real usage (compression makes `df` misleading) |
| When curious | `snapper list` · `snapper status N..M` | What an update changed |

Automatic, nothing to do: package cache cleanup (`paccache.timer`), SSD TRIM (`fstrim.timer`),
monthly btrfs scrub, hourly/daily snapshots with cleanup.

**If an update breaks something:** reboot, pick *Arch Linux snapshots* in GRUB, boot the snapshot
from before the update, then follow "Recovering from a bad update" in [install.md](install.md).

## Changing the dotfiles

Everything in `~/.config/<app>` is a symlink into `~/.dotfiles`, so edit either path; it is the same file.

| Change | Then |
| --- | --- |
| Hyprland config | Saves apply immediately. Check with `hyprctl configerrors` and `~/.config/hypr/scripts/check_config.sh` |
| waybar / swaync | waybar reloads its style on save; `systemctl --user restart waybar` / `swaync-client -R -rs` for config |
| New app config | `mkdir -p ~/.dotfiles/<app>/.config/<app>`, move the files in, add `<app>` to `STOW_PACKAGES` in `bootstrap.sh`, run `./bootstrap.sh --only stow` |
| New package | Add it to `packages/pacman.txt` or `aur.txt` (right group), install it as usual |
| Machine-only settings | `~/.zshrc.local`, `~/.gitconfig.local` (not in the repo) |

Then `git commit` and `git push github && git push origin`.

## When something misbehaves

| Symptom | Try |
| --- | --- |
| Bar, notifications or OSD gone | `systemctl --user restart waybar` (or `swaync`, `swayosd`); `journalctl --user -u waybar -b` for why |
| App not opening in its scratchpad | `hyprctl -j clients \| jq '.[].class'`, then fix the class in `hypr/configs/scratchpads.lua` |
| Keybinding does nothing | `Super+F1` to check it exists; `hyprctl configerrors` |
| Session hung | `Ctrl+Alt+F2` → log in → `uwsm stop` or `loginctl terminate-user $USER` |
| Right monitor flickers | Set its mode to `2560x1440@59.95` in `hypr/configs/profiles/desktop.lua` |
| Boot broken | GRUB → snapshots (above), or the Arch ISO + `arch-chroot` |
