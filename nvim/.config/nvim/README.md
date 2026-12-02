# Neovim shortcuts

Space is the leader. Uppercase letters require Shift: `Space+D` opens the Debug
prefix; `Space+d` opens diagnostics immediately. Requires Neovim 0.12+,
`tree-sitter-cli` 0.26.1+, and the plugins pinned in `lazy-lock.json`.

## Find shortcuts while editing

- Pause after a prefix such as `Space`, `Space+f`, or `Space+D` for WhichKey hints
  after 200 ms. Insert mode has no automatic hints; mapping timeout stays 300 ms.
- `Space+?` or `Space+fk`: search mappings by key or description. The list includes
  normal, insert, visual, select, operator-pending, and terminal modes, plus local
  mappings for the current buffer. Enter closes this lookup without running an
  action; Escape cancels it. In Telescope's insert prompt, Escape first switches
  to normal mode; a second Escape closes it.
- `Space+fK`: show only current-buffer mappings. LSP, Git, Rust, completion, and
  text-object mappings appear once their plugin attaches or their mode is used.
- `:help` documents native Vim commands that are not custom mappings.

## Preserved editing controls

`Ctrl+s` saves; `Space+sn` saves without autocommands (including format-on-save).
`Ctrl+q` quits a window. Both `jk` and Escape leave Insert mode.

Tab/Shift+Tab switch buffers; `Space+b` creates one. `Space+x` closes a buffer,
prompting to save/discard/cancel if modified. `Space+sc` closes a split;
`Space+x` has no longer mapping beneath it, so buffer-close responds immediately.

`Space+|` / `Space+-` split vertically/horizontally; `Space+se` equalizes splits.
Ctrl+h/j/k/l move between splits; arrow keys resize them. `Space+to/tx/tn/tp`
create/close/advance/return tabs. `Space+lw` toggles wrapping.

## Search, code, and Git

| Keys | Action |
| --- | --- |
| `Space+ff`, `Space+gf`, `Space+fg` | Files, Git files, project text |
| `Space+fb`, `Space+fr`, `Space+fd` | Buffers, recent files, diagnostics |
| `Space+d`, `Space+q` | Diagnostic popup, diagnostic location list |
| `gd`, `gD`, `gr`, `gI` | Definition, declaration, references, implementation |
| `Space+ct`, `Space+cd`, `Space+cw`, `Space+cr` | Type definition, document/workspace symbols, rename |
| `Space+ca` | Code action (also visual selection); specialized Rust action in normal mode |
| `Space+cf` | Format buffer |
| `]c`, `[c` | Next/previous Git hunk; native navigation in diff windows |
| `Space+gp`, `Space+gs`, `Space+gr`, `Space+gb` | Preview, stage, reset hunk, line blame |

Git actions are buffer-local; stage/reset also accept visual selections. Reset
restores the hunk/selected lines from Git's index. It is not an undo action.

Formatting uses [conform.nvim](https://github.com/stevearc/conform.nvim). Dedicated
formatters (installed by Mason): stylua (Lua), prettier (Markdown, 120 columns),
shfmt (shell, 4 spaces), ruff fix + import sorting + format (Python). These also run
on save. `Space+cf` uses them when available, otherwise exactly one formatting-capable
language server (ordered by name, then client ID), and reports when there is none.
Language servers never format on save. TypeScript's server formatting is disabled
and no TypeScript formatter is configured; add one to `formatters_by_ft` in
`lua/plugins/conform.lua`. `:ConformInfo` shows what applies to the current buffer.

Tailwind attaches to the nearest frontend package with Tailwind dependencies or
a Tailwind configuration, rather than using the whole Git repository. Its file
scan excludes generated directories such as `target`, `dist`, and `node_modules`.

## Completion

Completion is [blink.cmp](https://github.com/saghen/blink.cmp) (sources: LSP, paths,
snippets; signature help while typing arguments). In Insert mode: Ctrl+n/p select
items, Ctrl+y confirms, Ctrl+Space opens completion (press again to toggle docs),
Ctrl+e cancels, Ctrl+b/f scroll documentation, and Ctrl+l/h jump forward/backward
through snippet placeholders.

There is no terminal plugin: use a tmux split (`Ctrl+A |`) or the Hyprland
terminal scratchpad (`Super+Shift+Return`).

## Debugging

All old `Space+d…` debugger mappings moved to `Space+D…`; there are no lowercase
aliases, so the diagnostic popup no longer waits for a possible debugger key.

| Keys | Action |
| --- | --- |
| `Space+Db` / F9 | Toggle breakpoint |
| `Space+DB` | Conditional breakpoint |
| `Space+Dl` | Log point |
| `Space+Dc` / F5 | Continue |
| `Space+Dp`, `Space+Dr`, `Space+Dq` / Shift+F5 | Pause, restart, terminate |
| `Space+Do` / F10 | Step over |
| `Space+Di` / F11 | Step into |
| `Space+DO` / Shift+F11 | Step out |
| `Space+Du`, `Space+De` | Toggle UI, evaluate expression/visual selection |
| `Space+DR`, `Space+Df`, `Space+Dw` | Toggle REPL, focus frame, hover widget |
| Rust: `Space+DC`, `Space+Ds`, `Space+DL` | Debug current target, choose target, repeat last |

Rust keeps `Space+rc/rs/rl` for running current/selected/last targets,
`Space+ts/tl` for selected/last tests, `Space+a` for code actions, and `K` for
hover actions. Rust shortcuts are local and removed when the filetype changes.
Existing adapters remain in use; debugging still needs an adapter and a target.

## Validation

Run `tests/check.sh` with the configured plugins installed. It copies this config
and uses installed plugin code with isolated data/cache/state directories. Plugin,
parser, and tool installation is disabled. `NVIM_TEST_PLUGINS` overrides the plugin
directory; `NVIM_TEST_WHICH_KEY` can point to a separate WhichKey checkout.

The checks cover startup, mappings (and that removed plugins left their keys free),
LSP configuration, Rust scope, formatter selection, the debugger and the shortcut
picker. Interactive acceptance also includes help popups, modified-buffer
confirmation, completion, and debugging an actual target. Verify function keys in
Ghostty both directly and through tmux: headless tests cannot establish terminal
key delivery.
