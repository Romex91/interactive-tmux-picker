# interactive-tmux-picker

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
git clone https://github.com/Romex91/interactive-tmux-picker ~/.interactive-tmux-picker
echo '[ -f ~/.interactive-tmux-picker/tmux-picker.sh ] && source ~/.interactive-tmux-picker/tmux-picker.sh' >> ~/.bashrc
```

Open a new terminal. Run `tmux-picker` to open the menu by hand.

## Keys

- **↑ ↓** move between sessions and `+ new session`.
- **Type** to filter. The same text names a new session.
- **Enter** attaches to a session, or creates one on `+ new session`. Creating needs a typed name; without one, a red banner asks for it.
- **Ctrl-X** kills the highlighted session.
- **Esc** drops you to a plain shell.

The right pane previews the highlighted session's screen. Detached sessions are listed first, most recent first. Inside tmux the menu opens as a popup and switches sessions.

## When it opens

On its own, the menu opens in SSH logins and VS Code terminals, when you're not already in tmux. It stays out of these shells, so they don't hang:

- Shells without a terminal.
- VS Code's hidden environment-reading shell.
- AI coding agent shells: Claude Code, Codex, Cursor, Gemini CLI, Cline, OpenCode, Amp, Augment, Kiro, Trae, and any agent that sets `AGENT` or `AI_AGENT`. The full list is `_TMUX_PICKER_AGENT_VARS` in `tmux-picker.sh`.

To skip it for one tool, set `TMUX_PICKER_DISABLE=1` in that tool's environment. To open it only by hand, delete the `if` block at the end of `tmux-picker.sh`.
