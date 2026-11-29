# tmux Session Workflows

`tsw` saves tmux sessions, windows, pane layouts, and working directories. It restores active sessions and relaunches tracked foreground programs that were still running. Paused sessions stay saved until you resume them.

## Setup

Use tmux and Python 3.11 or later. The plugin was tested on Linux with tmux 3.8. Clone the repository.

```sh
git clone https://github.com/m-malanchuk/tmux-plugins.git
```

Add the checkout’s `session-workflows/` directory to your `PATH`. Add this line to your tmux config with the path to your checkout.

```tmux
run-shell '"/absolute/path/to/session-workflows/tsw" _install'
```

The plugin restores saved active sessions on the first attach to a new tmux server. Session Rows is optional.

## Track a foreground program

Run the executable and its arguments through `tsw run` in any shell:

```sh
tsw run -- npm run dev
tsw run -- python worker.py
```

When the program exits or you stop it with `Ctrl+C`, the pane stays open and the command is cleared from the next restore. A command that was still running starts again from the beginning when restored.

For optional automatic tracking in zsh, source the integration at the end of `.zshrc`, after your aliases.

```zsh
source "/absolute/path/to/session-workflows/tsw.zsh"
```

This tracks foreground commands entered inside tmux, including aliases. Start a command with a space to skip recording it.

## Pause, resume, and close

| Command | Behavior |
| --- | --- |
| `tsw list` | List saved sessions and their states, even when tmux is stopped. |
| `tsw pause` | Save and stop the current session. |
| `tsw pause work` | Save and stop the named session. |
| `tsw pause --others` | Pause every session except the current one. Run this inside tmux. |
| `tsw pause --all` | Pause every open session. |
| `tsw resume work` | Resume one paused session using the configured resume mode. |
| `tsw resume --mode new work` | Resume one paused session as a separate session. |
| `tsw resume --all --mode new` | Bring back all paused sessions as separate sessions. |

Press **Prefix**, then **Shift+p** to pause the current session after confirmation. Press **Prefix**, then **comma** to close it and exclude it from automatic restoration. When another session is available, tmux switches to it. Closing the last session returns you to the terminal.

With the default `auto` mode, resuming one workflow from inside tmux replaces the current session if it has one idle pane. From outside tmux or with `--all`, it creates separate sessions. Set `resume_mode` to `new` to always create separate sessions, or to `current` to require a single-pane destination inside tmux.

## Presets

Put presets in `~/.config/tsw/presets.toml`, or use `TSW_PRESETS` to select the file. This preset opens a monitor session with a program window and a shell window.

```toml
[settings]
resume_mode = "auto"

[presets.monitor]
autostart = true

[[presets.monitor.windows]]
name = "system"
cwd = "~"
command = ["btop"]

[[presets.monitor.windows]]
name = "shell"
cwd = "~"
```

`autostart = true` creates the preset on startup when there is no saved session with that name. Once the session is open, changes to its windows and directories are saved. A preset closed with **Prefix**, then **comma** stays closed until you explicitly start it again with `tsw start --preset monitor`.

Use a command array to launch an executable with arguments, or a string to run a POSIX shell script. Omit `command` to open a shell. Paths in `cwd` must be absolute or start with `~`.

## Saved state

By default, state lives in `~/.local/state/tsw/state.json`. The plugin honors `XDG_STATE_HOME` and a direct `TSW_STATE` override. It checks for changes every 15 seconds and rewrites the file only when its contents change.

State includes session structure, paths, and tracked command text or arguments. Terminal output and scrollback are excluded. Keep passwords and tokens out of tracked command lines.
