#!/usr/bin/env bash
# Source this from ~/.bashrc. Needs tmux and fzf >= 0.53.

# tmux-picker: fzf menu of tmux sessions plus a "+ new session" row.
#   Up/Down       move between sessions and "+ new session"
#   type          filter sessions; the text is also the new session's name
#   Enter         attach, or create on "+ new session" (needs a typed name)
#   Ctrl-X        kill the highlighted session
#   Esc           plain shell
# Rows: hidden id, then what's shown. Detached first, most recent first.
# $1 is the typed text. The new row contains it, so it always matches.
_tmux_picker_list() {
  local query=${1:-} attached activity name windows state
  tmux list-sessions -F '#{session_attached}	#{session_activity}	#{session_name}	#{session_windows}' 2>/dev/null |
    sort -t$'\t' -k1,1n -k2,2nr |
    while IFS=$'\t' read -r attached activity name windows; do
      if ((attached)); then state=$'\e[32mattached\e[0m'; else state=$'\e[33mdetached\e[0m'; fi
      printf '%s\t%s\t%s win\t%s\t\e[2m%s\e[0m\n' "$name" "$name" "$windows" "$state" \
        "$(date -d "@$activity" '+%b %d %H:%M')"
    done
  if [[ -n $query ]]; then
    printf '__new__\t\e[36m+ new session "%s"\e[0m\n' "$query"
  else
    printf '__new__\t\e[36m+ new session\e[0m\n'
  fi
}
export -f _tmux_picker_list

tmux-picker() {
  if ! command -v fzf >/dev/null; then
    tmux new -As main
    return
  fi

  local out query pick name header='↑↓ select · enter open · ctrl-x kill · esc shell'
  out=$(_tmux_picker_list | fzf --ansi --reverse --height=60% --tmux=80%,70% \
    --with-shell='bash -c' --delimiter='\t' --with-nth=2.. --tabstop=4 --print-query \
    --prompt='tmux › ' --border=rounded --border-label=' tmux sessions ' \
    --header="$header" \
    --preview='[ {1} = __new__ ] && echo "Type a name, then Enter creates the session." || tmux capture-pane -ep -t ={1}:' \
    --preview-window='right,60%,border-left' \
    --bind="change:change-header($header)+reload(_tmux_picker_list {q})" \
    --bind="focus:change-header($header)" \
    --bind='enter:transform:[[ {1} == __new__ && -z {q} ]] && printf "change-header:\e[1;97;41m  Type a name of the session  \e[0m" || echo accept' \
    --bind='ctrl-x:execute-silent([ {1} = __new__ ] || tmux kill-session -t ={1})+reload(_tmux_picker_list {q})')
  (($? == 130)) && return 0 # Esc / Ctrl-C

  query=$(sed -n 1p <<<"$out")
  pick=$(sed -n 2p <<<"$out" | cut -f1)

  if [[ $pick != __new__ ]]; then
    if [[ -n $TMUX ]]; then tmux switch-client -t "=$pick"; else tmux attach -t "=$pick"; fi
    return
  fi

  name=$query
  if [[ -n $TMUX ]]; then
    tmux new -d -s "$name" && tmux switch-client -t "=$name"
  else
    tmux new -s "$name"
  fi
}

# Variables AI coding agents set in their shells. A menu there would hang the agent.
# AGENT and AI_AGENT are proposed cross-tool conventions; the rest are per tool.
_TMUX_PICKER_AGENT_VARS=(
  AGENT AI_AGENT
  CLAUDECODE CLAUDE_CODE_ENTRYPOINT # Claude Code
  CODEX CODEX_CLI CODEX_SANDBOX CODEX_THREAD_ID # Codex
  CURSOR_AGENT # Cursor agent terminals
  GEMINI_CLI # Gemini CLI
  CLINE_ACTIVE # Cline
  OPENCODE OPENCODE_CLIENT # OpenCode
  AMP_CURRENT_THREAD_ID # Amp
  AUGMENT_AGENT # Augment
  KIRO_AGENT_PATH # Kiro
  TRAE_AI_SHELL_ID # Trae
)

_tmux_picker_in_agent() {
  local var
  for var in "${_TMUX_PICKER_AGENT_VARS[@]}"; do
    [[ -n ${!var:-} ]] && return 0
  done
  return 1
}

# Open the picker in SSH logins and VS Code terminals, outside tmux.
# Skipped without a terminal, in VS Code's hidden environment-reading shell,
# in agent shells, and when TMUX_PICKER_DISABLE is set.
if [[ $- == *i* && -t 0 && -t 1 && -z $TMUX && -z $VSCODE_RESOLVING_ENVIRONMENT && -z ${TMUX_PICKER_DISABLE:-} ]] &&
  ! _tmux_picker_in_agent &&
  [[ -n $SSH_CONNECTION || $TERM_PROGRAM == vscode ]]; then
  tmux-picker
fi
