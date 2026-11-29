# tmux Session Rows

Session Rows gives each tmux session its own row at the bottom of the terminal, with its windows and right-hand status alongside it. It inherits your tmux theme and highlights the current session across the whole row. When you have more than five sessions, the visible rows shift to keep the current session in view.

## Installation

With Bash and a running tmux server, clone and load the plugin in one command. Tested with tmux 3.8.

```sh
git clone https://github.com/m-malanchuk/tmux-plugins.git && tmux run-shell "\"$PWD/tmux-plugins/session-rows/session-rows.tmux\""
```

To load the plugin automatically, add `run-shell '"/absolute/path/to/session-rows.tmux"'` near the end of your tmux config, after your theme and the plugin options below.

## Switching sessions

- `Prefix`, then `Up` moves to the previous session.
- `Prefix`, then `Down` moves to the next session.
- `Prefix`, then `s` opens the session picker.

Use your configured prefix, for example `Ctrl+Space` or the tmux default `Ctrl+B`.

## Configuration

Put the global settings (`-g`) before the plugin load line in your tmux config. Session settings (`-t`) require the named session to exist. Apply them after creating the session, or prepend `tmux` to run them from a shell inside tmux.

- **Layout and keys**

  ```tmux
  # Reserve 10 columns for the session name and truncate longer names.
  set -g @session-rows-name-width 10
  # Show a dot next to the current session. The default is off.
  set -g @session-rows-show-marker on

  # Set the keys pressed after Prefix. These are the defaults.
  set -g @session-rows-previous-key Up
  set -g @session-rows-next-key Down
  set -g @session-rows-choose-key s
  ```

- **Session colors**

  ```tmux
  # Color the work session name when it is inactive.
  set -t work @session-rows-color '#79b8ff'
  # Set the personal row background. fill also covers unused columns.
  set -t personal @session-rows-style 'bg=#244c3d,fill=#244c3d'
  # Set the selected work row colors, including the space between fields.
  set -t work @session-rows-active-style 'fg=#ffffff,bg=#314b6a,fill=#314b6a'
  ```

  Colors embedded in your window formats still apply. For example, the current window can have an orange background within a dark-blue session row.

- **Example: show a clock in the personal session**

  ```tmux
  # Keep the session name and window list. Change only the right-hand text.
  set -t personal status-right 'Personal  %H:%M '
  ```

  A session without a local `status-right` uses the global value. Set it to `''` to leave the right side blank.

- **Example: give the scratch session a compact summary**

  ```tmux
  # Replace the standard row with the session name, window count, and date.
  set -t scratch @session-rows-format ' #{session_name}  Windows: #{session_windows} #[align=right]%d.%m.%Y '
  ```

  A custom row can use tmux format variables, style directives, and date or time fields.
