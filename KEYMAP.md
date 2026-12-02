# Keymap

Everything you can press, by layer. Inside Hyprland, **`Super+F1`** always shows the live
list of desktop bindings (built from the descriptions in `hypr/configs/keybinds.lua`), so
if this file and the desktop disagree, the desktop is right.

Layers, from outside in, never overlap:

| Layer | Modifier | Example |
| --- | --- | --- |
| Hyprland (desktop) | `Super` | `Super+→` focus the window on the right |
| tmux (inside the terminal) | `Alt`, or the prefix `Ctrl+A` | `Alt+→` focus the tmux pane on the right |
| Neovim | `Ctrl`, leader `Space` | `Ctrl+L` focus the split on the right |

## Hyprland

### Apps and tools

| Keys | Action |
| --- | --- |
| `Super+Return` | Terminal (Ghostty) |
| `Super+D` | App launcher (rofi: apps, `run`, open windows, files) |
| `Super+B` | Browser |
| `Super+E` · `Super+Shift+E` | Thunar · yazi (terminal file manager) |
| `Super+C` | Clipboard history (pick an entry to copy it again) |
| `Super+.` | Emoji picker |
| `Super+Shift+C` | Color picker: click a pixel, hex code goes to the clipboard |
| `Super+F1` | Show all desktop keybindings |
| `Super+F2` | Night light on/off (it also switches on at 21:00 and off at 07:00) |

### Windows

| Keys | Action |
| --- | --- |
| `Super+Q` · `Super+Shift+Q` | Close · kill (for frozen apps) |
| `Super+←↑→↓` | Focus window in that direction |
| `Super+Ctrl+←↑→↓` | Move window in that direction |
| `Super+Shift+←↑→↓` | Resize (hold to repeat) |
| `Super+left drag` · `Super+right drag` | Move · resize with the mouse |
| `Super+V` | Toggle floating |
| `Super+O` | Pin a floating window (stays visible on every workspace) |
| `Super+J` | Toggle split direction (side by side ↔ stacked) |
| `Super+Shift+F` · `Super+Ctrl+F` | Maximize (bar stays) · real fullscreen |

### Workspaces

| Keys | Action |
| --- | --- |
| `Super+1…0` | Go to workspace 1–10 (press again to jump back) |
| `Super+Shift+1…0` | Move window there and follow it |
| `Super+Ctrl+1…0` | Send window there, stay here |
| `Super+Tab` · `Super+Shift+Tab` | Next · previous workspace on this monitor |
| `Super+scroll` | Same as `Super+Tab`, with the mouse wheel |

Workspaces 1–5 are on the **left** (240 Hz) monitor, 6–10 on the **right** (180 Hz).

| Workspace | Purpose |
| --- | --- |
| 1 · coding | Opens a fullscreen Ghostty attached to tmux session `main` |
| 5 · games | Steam games are moved here automatically |
| 6 · browser | Opens Chrome; Chrome windows always go here |

### Scratchpads

Overlays that slide over the current monitor. The first press starts the app, after that the
same key shows and hides it, and the app keeps running while hidden.

| Keys | Scratchpad |
| --- | --- |
| `Super+Shift+Return` | Terminal (tmux session `scratch`, survives hiding) |
| `Super+Shift+M` | Spotify |
| `Super+Shift+P` | 1Password |
| `Super+Shift+V` | Volume mixer (pwvucontrol) |
| `Super+Shift+B` | btop |
| ``Super+` `` | Show/hide the **stash** |
| ``Super+Shift+` `` | Put the focused window into the stash |

The stash is a parking spot for any window, like a chat or docs page you want out of the way.

### Screenshots

All captures are copied to the clipboard and saved to `~/Pictures/Screenshots`.

| Keys | Action |
| --- | --- |
| `Print` | All monitors |
| `Super+Shift+S` | Select an area |
| `Alt+Print` | Active window |
| `Super+Shift+A` | Select an area, then annotate in satty |

The notification for a capture has an **Open** button. In satty, **Enter** copies and saves,
and **Esc** throws it away. Tools: arrow, rectangle, text, highlight, blur and pixelate (for hiding passwords), crop.

### Notifications, audio, session

| Keys | Action |
| --- | --- |
| `Super+N` | Notification center (history, DND, media, Wi-Fi/Bluetooth/night light toggles) |
| `Super+Shift+N` | Do not disturb on/off |
| Volume keys · mute · mic mute | Volume with on-screen display (up to 150%) |
| Media keys | Play/pause, next, previous (whatever is playing) |
| Brightness keys | Brightness with on-screen display (laptop) |
| `Super+Space` | Keyboard layout PL ↔ DE |
| `Super+L` | Lock screen |
| `Super+P` · `Ctrl+Alt+Del` | Power menu: **l**ock, log**e**ut, s**u**spend, **r**eboot, **s**hutdown |

### Mouse on the bar (waybar)

| Where | Click |
| --- | --- |
| Music (left) | Play/pause |
| Volume slider | Drag to set volume |
| CPU / RAM / GPU | Toggle the btop scratchpad |
| PL/DE | Switch layout |
| Network | nmtui |
| Bluetooth | Bluetooth manager |
| Bell (far right) | Left: notification center · right: do not disturb |

## Terminal: tmux

Prefix is **`Ctrl+A`** (press it, release, then the key).

| Keys | Action |
| --- | --- |
| `Alt+1…9` | Go to window 1–9 (no prefix) |
| `Alt+←↑→↓` | Focus pane (no prefix) |
| `Ctrl+A` `c` | New window |
| `Ctrl+A` `|` · `Ctrl+A` `-` | Split side by side · stacked |
| `Ctrl+A` `x` · `Ctrl+A` `&` | Close pane · close window |
| `Ctrl+A` `z` | Zoom the pane (toggle) |
| `Ctrl+A` `,` | Rename window |
| `Ctrl+A` `d` | Detach (session keeps running) |
| `Ctrl+A` `s` | Switch session (`main`, `scratch`, …) |
| `Ctrl+A` `[` | Scroll/copy mode (`q` to leave) |
| `Ctrl+A` `r` | Reload tmux config |
| Mouse | Click panes/windows, drag borders, wheel scrolls |

## Shell: zsh

| Keys | Action |
| --- | --- |
| `Ctrl+R` | Fuzzy search history |
| `Ctrl+T` | Fuzzy-pick files and insert their paths |
| `Alt+C` | Fuzzy-pick a directory and cd into it |
| `Tab` | Completion menu, fuzzy-filterable (fzf-tab) |
| `↑` · `↓` | History matching what you have already typed |
| `→` or `End` | Accept the grey autosuggestion |
| `Ctrl+←` · `Ctrl+→` | Jump by word |
| `Esc Esc` | Prefix the command (or the previous one) with `sudo` |
| `Ctrl+X Ctrl+E` | Edit the current command in nvim |

| Command | Action |
| --- | --- |
| `z <part of path>` · `zi` | Jump to a frequently used directory · pick one interactively |
| `y` | yazi; quitting leaves the shell in the directory you browsed to |
| `ls` · `ll` · `lt` | eza listing · long with git status · tree |

## File manager: yazi

| Keys | Action |
| --- | --- |
| `h j k l` / arrows | Navigate (`l`/Enter opens) |
| `Space` · `v` | Select · visual select |
| `y` · `x` · `p` | Copy · cut · paste |
| `d` · `a` · `r` | Trash · create (end with `/` for a directory) · rename |
| `/` · `z` | Find in folder · jump with zoxide |
| `.` | Show hidden files |
| `~` | Help |
| `q` | Quit |

## Editor: Neovim

Leader is `Space`. Pause after `Space` (or `Space+f`, `Space+D`, …) and which-key shows what follows.
`Space+?` searches every mapping. The full list is in [nvim/.config/nvim/README.md](nvim/.config/nvim/README.md).
The essentials:

| Keys | Action |
| --- | --- |
| `jk` | Leave insert mode |
| `Ctrl+S` · `Ctrl+Q` | Save · quit window |
| `Space+ff` · `Space+fg` · `Space+fb` · `Space+fr` | Find files · grep project · buffers · recent files |
| `Tab` · `Shift+Tab` · `Space+x` | Next · previous buffer · close buffer |
| `Space+|` · `Space+-` · `Ctrl+H/J/K/L` | Split vertical · horizontal · move between splits |
| `gd` · `gr` · `gI` · `K` | Definition · references · implementation · hover docs |
| `Space+ca` · `Space+cr` · `Space+cf` | Code action · rename · format |
| `Space+d` · `Space+fd` | Diagnostic under cursor · all diagnostics |
| `Space+gp` · `Space+gs` · `Space+gr` · `Space+gb` | Git hunk: preview · stage · reset · blame line |
| `Space+Db` / `F9` · `Space+Dc` / `F5` | Breakpoint · continue (debugger) |
| `Space+rc` · `Space+ts` | Rust: run target · pick a test |
