# Neovim shortcuts

Space is the leader. Uppercase letters require Shift: `Space+D` opens the Debug
prefix; `Space+d` opens diagnostics immediately. Requires Neovim 0.11+ and the
plugins pinned in `lazy-lock.json` (validated with Neovim 0.12.5).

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
prompting to save/discard/cancel if modified. `Space+xs` still closes a split:
press `s` within the 300 ms timeout, or wait after `Space+x` to close the buffer.

`Space+|` / `Space+-` split vertically/horizontally; `Space+se` equalizes splits.
Ctrl+h/j/k/l move between splits; arrow keys resize them. `Space+to/tx/tn/tp`
create/close/advance/return tabs. `Space+lw` toggles wrapping; `s` invokes Flash.

## Search, code, and Git

| Keys | Action |
| --- | --- |
| `Space+ff`, `Space+gf`, `Space+fg` | Files, Git files, project text |
| `Space+fb`, `Space+fr`, `Space+fd`, `Space+ft` | Buffers, recent files, diagnostics, TODOs |
| `Space+d`, `Space+q` | Diagnostic popup, diagnostic location list |
| `gd`, `gD`, `gr`, `gI` | Definition, declaration, references, implementation |
| `Space+ct`, `Space+cd`, `Space+cw`, `Space+cr` | Type definition, document/workspace symbols, rename |
| `Space+ca` | Code action (also visual selection); specialized Rust action in normal mode |
| `Space+cf` | Format buffer |
| `]c`, `[c` | Next/previous Git hunk; native navigation in diff windows |
| `Space+gp`, `Space+gs`, `Space+gr`, `Space+gb` | Preview, stage, reset hunk, line blame |

Git actions are buffer-local; stage/reset also accept visual selections. Reset
restores the hunk/selected lines from Git's index. It is not an undo action.

Manual formatting and none-ls format-on-save select one client: none-ls when a
formatter is available for the filetype, otherwise the first formatting-capable
LSP ordered by name then client ID. Calls are synchronous with a three-second
timeout. TypeScript's LSP formatting stays disabled so Prettier handles it.
`Space+cf` reports when no formatter is available. Format-on-save remains limited
to buffers attached to none-ls with formatting support.

## Harpoon and terminal

`Space+h` adds a file; `Space+H` opens the editable Harpoon menu; `Space+fh` searches
its files. Ctrl+1–9 select slots 1–9; **Ctrl+0 selects slot 10** (replacing the
unusable `<C-10>` mapping). Lists retain Harpoon's existing working-directory
scope and persistence. The Telescope picker resolves relative files against that
list's root, including entries after empty slots.

Ctrl+backtick toggles ToggleTerm. Use Ctrl+backslash followed by Ctrl+n to leave
terminal input mode. Ctrl+h/j/k/l then navigate editor splits normally.

In Insert mode: Ctrl+n/p select completion items, Ctrl+y confirms, Ctrl+Space
opens completion, Ctrl+e cancels, Ctrl+b/f scroll documentation, and Ctrl+l/h
expand or move forward/backward through snippets. These keys retain their
existing behavior; snippet navigation also works in Select mode.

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

The checks cover startup, mappings, LSP configuration, Rust scope, format-provider
selection, and Harpoon behavior. Interactive acceptance also includes help popups,
modified-buffer confirmation, completion, and debugging an actual target. Verify
Ctrl+number, function keys, and Ctrl+backtick in Ghostty both directly and through
tmux: headless tests cannot establish terminal key delivery.
