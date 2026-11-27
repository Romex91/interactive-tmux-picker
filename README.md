# tmux-picker

A small fzf menu that opens when you start a terminal, so you always land in a tmux session that survives disconnects.

```
╭──────────────── tmux sessions ────────────────╮
│ tmux › wo                                     │
│ ↑↓ select · enter open · ctrl-x kill · esc    │
│ ▌ work    2 win   detached    Nov 27 18:42    │
│ ▌ + new session "wo"                          │
╰───────────────────────────────────────────────╯
```

## Install

Needs bash, [tmux](https://github.com/tmux/tmux) and [fzf](https://github.com/junegunn/fzf) 0.53 or newer. Linux only (uses GNU `date`).

```bash
git clone https://github.com/Romex91/tmux-picker ~/.tmux-picker
echo '[ -f ~/.tmux-picker/tmux-picker.sh ] && source ~/.tmux-picker/tmux-picker.sh' >> ~/.bashrc
```

Open a new terminal. Run `tmux-picker` to open the menu by hand.

## Keys

- **↑ ↓** move between sessions and `+ new session`.
- **Type** to filter. The same text names a new session.
- **Enter** attaches to a session, or creates one on `+ new session` (auto name when nothing is typed).
- **Ctrl-X** kills the highlighted session.
- **Esc** drops you to a plain shell.

The right pane previews the highlighted session's screen. Detached sessions are listed first, most recent first. Inside tmux the menu opens as a popup and switches sessions.

## When it opens

On its own, the menu opens in SSH logins and VS Code terminals, when you're not already in tmux. It stays out of shells without a terminal, VS Code's hidden environment shell and Claude Code shells, so those don't hang.

To open it only by hand, delete the `if` block at the end of `tmux-picker.sh`.
