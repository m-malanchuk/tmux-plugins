#!/usr/bin/env bash
set -euo pipefail

plugin_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
refresh_script=$plugin_dir/refresh-session-rows
refresh_command="'${refresh_script//\'/\'\\\'\'}'"

previous_key=$(tmux show-options -gqv @session-rows-previous-key)
next_key=$(tmux show-options -gqv @session-rows-next-key)
choose_key=$(tmux show-options -gqv @session-rows-choose-key)
tmux bind-key "${previous_key:-Up}" switch-client -p
tmux bind-key "${next_key:-Down}" switch-client -n
tmux bind-key "${choose_key:-s}" choose-tree -s

for hook in session-created session-closed session-renamed; do
    tmux set-hook -g "${hook}[7380]" "run-shell \"$refresh_command\""
done

"$refresh_script"
