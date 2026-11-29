# Source this at the end of .zshrc.
[[ -n ${TMUX_PANE:-} ]] || return 0
: ${TSW_BIN:=${${(%):-%N}:A:h}/tsw}
[[ -x $TSW_BIN ]] || return 0

autoload -Uz add-zsh-hook

_tsw_start() {
    local line=$1
    if [[ $line == ' '* || $line == 'tsw '* ]]; then
        "$TSW_BIN" _event finish "$TMUX_PANE" "$PWD"
    else
        print -rn -- "${line:-$3}" | "$TSW_BIN" _event start "$TMUX_PANE" "$PWD"
    fi
    return 0
}

_tsw_finish() {
    "$TSW_BIN" _event finish "$TMUX_PANE" "$PWD"
    return 0
}

_tsw_cwd() {
    "$TSW_BIN" _event cwd "$TMUX_PANE" "$PWD"
    return 0
}

add-zsh-hook preexec _tsw_start
add-zsh-hook precmd _tsw_finish
add-zsh-hook chpwd _tsw_cwd

if [[ -n ${TSW_REPLAY:-} && -f $TSW_REPLAY ]]; then
    _tsw_replay_command=$(<"$TSW_REPLAY")
    rm -f -- "$TSW_REPLAY"
    unset TSW_REPLAY
    print -rn -- "$_tsw_replay_command" | "$TSW_BIN" _event start "$TMUX_PANE" "$PWD"
    eval "$_tsw_replay_command"
    unset _tsw_replay_command
fi
