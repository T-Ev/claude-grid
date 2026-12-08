<p align="center"><img src="assets/icon.png" width="96" alt=""></p>

<h1 align="center">Claude Grid</h1>

<p align="center">Right-click any folder. Get four Claude Code sessions in a 2×2 grid.</p>

---

## Install

Open PowerShell and paste:

```powershell
irm https://raw.githubusercontent.com/T-Ev/claude-grid/main/install.ps1 | iex
```

That's it. Right-click a folder, a drive, or the empty space inside a folder and choose **Open Claude Grid**.

> On Windows 11 the entry is under **Show more options** (or press <kbd>Shift</kbd>+<kbd>F10</kbd>). With the menu open, press <kbd>G</kbd> to select it (press it again if another entry such as **Give access to** shares the letter), then <kbd>Enter</kbd>.

## What it does

One Windows Terminal window, maximized, split into four panes. Each pane runs `claude` in the folder you clicked:

```
┌──────────┬──────────┐
│ claude   │ claude   │
├──────────┼──────────┤
│ claude   │ claude   │
└──────────┴──────────┘
```

When a session ends, the pane drops to a shell in the same folder.

## Requirements

- Windows 10 or 11
- [Windows Terminal](https://aka.ms/terminal) (built into Windows 11)
- [Claude Code](https://docs.claude.com/claude-code) on your `PATH`

## Options

Pass options by running the script directly:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/T-Ev/claude-grid/main/install.ps1))) -Command 'claude --continue'
```

| Option | Default | |
|---|---|---|
| `-Command` | `claude` | What each pane runs |
| `-Label` | `Open Claude &Grid` | Menu text (`&` sets the shortcut key) |
| `-Windowed` | off | Open at normal size instead of maximized |
| `-Uninstall` | | Remove Claude Grid |

Run the installer again to change options. It replaces the previous install.

## Uninstall

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/T-Ev/claude-grid/main/install.ps1))) -Uninstall
```

Or double-click `uninstall.cmd` from a downloaded copy.

## How it works

The installer adds one menu entry per user (under `HKCU\Software\Classes`) and writes an icon and a small launcher script, `grid.js`, to `%LOCALAPPDATA%\ClaudeGrid`. It needs no admin rights, installs no service, and runs nothing in the background.

Clicking the entry runs `grid.js` with `wscript.exe`, the Windows Script Host GUI runner, so no console window flashes. The script opens one Windows Terminal window with a single pane, waits for it to settle, then adds the other three panes with separate `wt` calls. The grid is complete about two seconds after the click.

Why not one `wt` command line? From Explorer, Windows Terminal runs the split actions while the new window is still appearing. A pane that appears under the mouse cursor grabs focus, so later splits land in the wrong pane and you get a 3+1 layout instead of 2×2. If a Terminal window is already open, `--maximized` plus the splits can also hang the whole Terminal process. Adding the splits after the window exists avoids both problems.

## License

MIT
