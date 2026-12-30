Personal configuration files for the tools I use daily (MacOS Specific):

## Layout
| In this repo | Where it goes |
|---|---|
| `aerospace/aerospace.toml` | `~/.config/aerospace/aerospace.toml` |
| `vscode/settings.json`, `vscode/keybindings.json` | `~/Library/Application Support/Code/User/` |
| `zsh/.zshrc` | `~/.zshrc` |
| `rex/init.lua` | `~/.config/rex/init.lua` |
| `yazi/keymap.toml` | `~/.config/yazi/keymap.toml` |
| `obsidian/.obsidian.vimrc` | the top folder of your vault |
| everything else in `obsidian/` | `.obsidian/` inside your vault |

These are copies of my live files, so back up your own before replacing them.

## Notes on each tool
- **[AeroSpace](https://nikitabobko.github.io/AeroSpace/guide)**: Tiling window manager. `alt`+number switches workspaces and `ctrl`+`h/j/k/l` moves focus. Common apps open on set workspaces: Vivaldi, Chrome and VS Code on 2, Obsidian on 3, Outlook, Slack and Zoom on 4, Word, PowerPoint, Zotero and Preview on 5, and Calendar on 6. Workspaces 1–5 stay on the main monitor and 6–9 on the second one. Window borders need [JankyBorders](https://github.com/FelixKratz/JankyBorders).
- **[VS Code](https://code.visualstudio.com/)**: Expects the Fira Code font (editor) and MesloLGS NF (terminal). Uses the Vim extension with `space` as the leader key and `jj` for escape, plus R-friendly shortcuts such as `cmd+shift+m` for the `|>` pipe. The activity bar is at the top and the sidebar is on the right. The R and Python paths in `settings.json` are blank, so fill in your own.
- **[Zsh](https://ohmyz.sh/)**: Requires Oh My Zsh, Powerlevel10k, `zsh-syntax-highlighting` and `zsh-autosuggestions`. vi mode is on by default. It also sets up `fzf`, `fd`, `bat`, `zoxide`, `lazygit`, `yazi` and [radian](https://github.com/randy3k/radian). Shortcuts for a Slurm cluster only load where Slurm is installed. `NVIM_APPNAME` points to a Neovim setup that isn't in this repo, so remove that line to use your own.
- **[Rex](https://superlogical.com/rex)**: A newer terminal from the team behind Ghostty, built on the same core (libghostty). Adds persistent sessions that survive disconnects and can be picked up from other devices, plus built-in remote access over SSH and Tailscale. Pane, tab and split shortcuts match my VS Code ones. Note that it is still early in its development cycle.
- **[yazi](https://yazi-rs.github.io/)**: Terminal file manager, opened with `v` or `y` from Zsh. Pressing `d` then `r` shows the selected files in a small floating Finder window (needs AeroSpace).
- **[Obsidian](https://obsidian.md/)**: The list of plugins I have enabled, plus hotkeys, appearance settings, CSS snippets and Vim mappings. `community-plugins.json` only lists plugins, so install them from Obsidian first. The Vim mappings need the `obsidian-vimrc-support` plugin and Obsidian's own Vim key bindings setting turned on.
- **[Ghostty](https://ghostty.org/)**: Another terminal I have set up. Its config isn't in this repo.

Keep gitleaks handy (`pre-commit install`) to avoid committing secrets.
