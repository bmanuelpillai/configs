# =============================================================================
#  ~/.zshrc
#
#  Load order matters. Sections run top to bottom:
#    1. PATH & environment   (must be silent: nothing here may print output)
#    2. Powerlevel10k instant prompt (disabled to prevent Rex/AeroSpace reflow glitches)
#    3. Oh My Zsh + plugins
#    4. Post-plugin settings (keybindings, highlighting, history)
#    5. Aliases & functions
#    6. External tools       (zoxide, fzf, Claude Code, conda)
#    7. Prompt               (Powerlevel10k theme + config)
#
#  Mac-only pieces are wrapped in `[[ $OSTYPE == darwin* ]]` and cluster-only
#  pieces in `command -v squeue`, so this file is safe to sync to the HPC.
#
#  Handy checks after editing:
#    zsh -n ~/.zshrc              # syntax check without running anything
#    time zsh -i -c exit          # measure startup time
#  To see what's slow: add `zmodload zsh/zprof` as the first line of this file
#  and `zprof` as the last line, open a new shell, then remove both.
# =============================================================================


# -----------------------------------------------------------------------------
# 1. PATH & ENVIRONMENT
# -----------------------------------------------------------------------------

# Keep PATH free of duplicates. In zsh, the lowercase array $path is tied to
# $PATH, so `typeset -U` keeps only the first copy of any entry added twice.
# fpath (where zsh looks for Tab-completion scripts) gets the same treatment.
typeset -U path PATH fpath FPATH

# Default editor for git commits, crontab, etc.
export EDITOR='nvim'
export VISUAL='nvim'
export NVIM_APPNAME='nvim-rex-lazy'

if [[ $OSTYPE == darwin* ]]; then
  # Homebrew: sets PATH, MANPATH, INFOPATH, and HOMEBREW_PREFIX in one step.
  [[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

  # Tab completions for Homebrew-installed tools (gh, fd, rg, zoxide, ...).
  # Must be on fpath before Oh My Zsh runs compinit in section 3.
  [[ -d "$HOMEBREW_PREFIX/share/zsh/site-functions" ]] &&
    fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)

  # rig (R version manager). Loaded after Homebrew so rig's R paths come first.
  [[ -r "$HOME/.local/bin/rigenv" ]] && source "$HOME/.local/bin/rigenv"

  # MacTeX binaries. Appended to the end since nothing else provides them.
  path+=(/Library/TeX/texbin)

  # Radian (nicer R console) should launch the rig-managed R.
  export RADIAN_R_BINARY=/usr/local/bin/R

  # Let pkg-config find Homebrew's libxml2 (needed only when building R
  # packages such as xml2 from source). Appends instead of overwriting, and
  # leaves LDFLAGS/CPPFLAGS alone so other builds (pip, brew) aren't affected.
  if [[ -n "$HOMEBREW_PREFIX" && -d "$HOMEBREW_PREFIX/opt/libxml2" ]]; then
    export PKG_CONFIG_PATH="$HOMEBREW_PREFIX/opt/libxml2/lib/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
  fi
fi


# -----------------------------------------------------------------------------
# 2. POWERLEVEL10K INSTANT PROMPT (Disabled)
#    Disabled so AeroSpace resizing a new Rex window doesn't duplicate the prompt.
# -----------------------------------------------------------------------------
# if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
#   source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
# fi


# -----------------------------------------------------------------------------
# 3. OH MY ZSH
#    Variables in this section must be set BEFORE oh-my-zsh.sh is sourced.
# -----------------------------------------------------------------------------
export ZSH="$HOME/.oh-my-zsh"

# No OMZ theme: Powerlevel10k is loaded directly from Homebrew in section 7.
ZSH_THEME=""

# Remind me when updates are available instead of auto-updating.
zstyle ':omz:update' mode reminder

# Tab completion treats - and _ as the same, so `mmr-an<Tab>` finds mmr_analysis.
# (Case-insensitive matching is already on by default in OMZ.)
HYPHEN_INSENSITIVE="true"

# Date format for timestamps shown by the `history` command.
HIST_STAMPS="dd-mm-yyyy"

# Turn off colored directories in `ls` output (delete this line to get colors back).
DISABLE_LS_COLORS="true"

# vi-mode plugin: change cursor shape with the mode.
#   1 = blinking block (normal mode), 5 = blinking beam (insert mode)
VI_MODE_SET_CURSOR=true
VI_MODE_CURSOR_NORMAL=1
VI_MODE_CURSOR_INSERT=5

# zsh-autosuggestions: suggest from history first, then from tab-completion
# (so you get suggestions even for commands you've never typed before).
# On the cluster, completion-based suggestions run a completion on every
# keystroke against the network filesystem and can lag, so use history only.
if command -v squeue >/dev/null; then
  ZSH_AUTOSUGGEST_STRATEGY=(history)
else
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
fi

# zsh-syntax-highlighting must stay LAST so it can wrap every other widget.
plugins=(
  git                       # git aliases: gst, gco, gp, gl, ...
  vi-mode                   # vim keybindings on the command line (vv opens $EDITOR)
  zsh-autosuggestions       # gray inline suggestions as you type
  zsh-syntax-highlighting   # colors commands as you type (keep last)
)

source "$ZSH/oh-my-zsh.sh"


# -----------------------------------------------------------------------------
# 4. POST-PLUGIN SETTINGS
#    These must come AFTER Oh My Zsh, or the plugins overwrite them.
# -----------------------------------------------------------------------------

# --- Vi mode ---------------------------------------------------------------
# How long zsh waits after Esc for a multi-key sequence (units of 10 ms).
# 10 = 0.1 s, so switching to normal mode feels instant.
KEYTIMEOUT=10

# --- Smart Tab -------------------------------------------------------------
# For paths, Tab always does real completion: it shows the menu of matching
# folders/files instead of grabbing whatever gray suggestion is showing (with
# the `completion` suggestion strategy that's just the first match, which made
# `cd Documents/<Tab>` jump into the alphabetically-first subfolder).
# "Path" means: the command is cd/pushd, or the word you're typing contains a
# /, or starts with ~ or .
# Anywhere else, a showing suggestion is accepted as before.
# Right arrow (or Ctrl-E) still accepts the gray suggestion anywhere.
smart-tab() {
  local -a words
  words=(${(z)LBUFFER})
  local cmd=${words[1]} cur=${words[-1]}
  [[ $LBUFFER == *[[:space:]] ]] && cur=''   # cursor is at the start of a new word

  if [[ -n "$POSTDISPLAY" &&                 # POSTDISPLAY holds the gray suggestion text
        $cmd != (cd|pushd) && $cur != */* && $cur != [~.]* ]]; then
    zle autosuggest-accept
  else
    zle expand-or-complete
  fi
}
zle -N smart-tab
bindkey '^I' smart-tab

# zsh-autosuggestions wraps every widget and clears the suggestion BEFORE the
# widget runs, which would leave POSTDISPLAY empty and make smart-tab always
# complete. fzf (section 6) rebinds Tab to fzf-completion, which then calls
# smart-tab, so neither of them may be wrapped.
ZSH_AUTOSUGGEST_IGNORE_WIDGETS+=(smart-tab fzf-completion)

# --- Directory completion ----------------------------------------------------
# OMZ already provides the arrow-key menu and case-insensitive/partial matching
# (`cd /u/l/b<Tab>` -> /usr/local/bin). These tune it for folders:
zstyle ':completion:*' list-dirs-first true          # folders above files in the menu
zstyle ':completion:*' squeeze-slashes true          # treat foo//bar as foo/bar
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories
                                                     # cd: folders here first, then dir stack
zstyle ':completion:*:cd:*' ignore-parents parent pwd  # cd ../<Tab> won't offer the folder you're in

# --- Syntax highlighting: no directory/path underlining ---------------------
ZSH_HIGHLIGHT_STYLES[path]='none'
ZSH_HIGHLIGHT_STYLES[path_prefix]='none'
ZSH_HIGHLIGHT_STYLES[path_pathseparator]='none'
ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]='none'

# Uncomment to also remove directory colors from the Tab-completion menu:
# zstyle ':completion:*' list-colors ''

# --- History & navigation --------------------------------------------------
# OMZ already shares history across open terminals; these add to it.
HISTSIZE=100000
SAVEHIST=100000
setopt HIST_IGNORE_ALL_DUPS   # a repeated command replaces its older copy
setopt HIST_IGNORE_SPACE      # start a command with a space to keep it out of history
setopt HIST_REDUCE_BLANKS     # trim extra whitespace before saving
setopt HIST_VERIFY            # expand !! / !$ onto the prompt before running
setopt AUTO_CD                # type a directory path directly without `cd`


# -----------------------------------------------------------------------------
# 5. ALIASES & FUNCTIONS
# -----------------------------------------------------------------------------

# --- Editors & file managers -------------------------------------------------
alias n='nvim'
alias co='code -n .'            # open the current folder in a new VS Code window

# Yazi shell wrapper: quitting with `q` leaves Zsh in the navigated folder.
if command -v yazi >/dev/null; then
  y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
  alias v='y'
fi

# --- Mac utilities (clipboard, floating Finder reveal, sleep) ----------------
# `pwd` prints the folder AND copies it to the clipboard (when run at the
# prompt, not in a pipe). `cpwd` copies without printing.
if [[ $OSTYPE == darwin* ]]; then
  alias cpwd="builtin pwd | tr -d '\n' | pbcopy"
  pwd() {
    local dir
    dir=$(builtin pwd "$@") || return
    print -r -- "$dir"
    [[ -t 1 ]] && print -rn -- "$dir" | pbcopy
  }

  # Fast pbcopy wrapper without `<` or `>` redirection:
  #   cb file.txt       -> copies file contents
  #   cb "hello world"  -> copies plain text
  #   cmd | cb          -> copies piped output
  cb() {
    if [[ ! -t 0 ]]; then
      pbcopy
    elif [[ -f "$1" ]]; then
      pbcopy < "$1"
    else
      print -rn -- "$*" | pbcopy
    fi
  }

  # Reveal file(s) or folder in a small floating Finder window (for browser
  # drag-and-drop) without changing how normal Finder tiles in AeroSpace.
  rr() {
    if (( $# == 0 )); then
      open -R .
    else
      open -R "$@"
    fi
    sleep 0.15
    aerospace layout floating
    osascript \
      -e 'tell application "Finder"' \
      -e 'if (count of windows) > 0 then' \
      -e 'set bounds of front window to {100, 100, 750, 500}' \
      -e 'set sidebar width of front window to 0' \
      -e 'end if' \
      -e 'end tell'
  }

  alias sleepmac='pmset sleepnow'
fi

# --- Git ---------------------------------------------------------------------
alias lg='lazygit'

# --- R -----------------------------------------------------------------------
# `r` and `R` open radian, except `R CMD ...` (build, check, INSTALL), which
# radian can't handle, so it goes to real R. `command R` always gives plain R.
# Note: `r` hides zsh's built-in `r` (rerun last command).
alias r='radian'
unalias R 2>/dev/null     # clear the old `alias R=radian` if this shell still has it
function R {
  if [[ $1 == CMD ]]; then
    command R "$@"
  else
    radian "$@"
  fi
}

# --- Shell housekeeping ------------------------------------------------------
alias reload='exec zsh'          # restart the shell to pick up .zshrc changes
alias zshrc='$EDITOR ~/.zshrc'   # edit this file

# Make a directory (including parents) and move into it: `mkcd new/folder`
mkcd() { mkdir -p -- "$1" && cd -- "$1"; }

# --- HPC (Slurm) -------------------------------------------------------------
# Only defined where Slurm exists (i.e., on the cluster).
if command -v squeue >/dev/null; then
  alias myq='squeue -u "$USER"'                       # my queued/running jobs
  alias noderep1="sinfo -o '%n %e %m %a %c %C'"       # host, free mem, mem, state, CPUs, CPU use
  alias noderep2='sinfo --Node --long'                # per-node summary
  alias noderep3='scontrol show node'                 # full node details

  # Start an interactive shell on a compute node (keeps work off login nodes).
  # Usage:    sint [time] [mem] [cpus] [extra srun flags...]
  # Example:  sint 04:00:00 16G 8
  #           sint 04:00:00 32G 8 --gres=gpu:1 --partition=gpu
  # Defaults: 2 hours, 8 GB, 4 CPUs
  sint() {
    srun --pty \
      --time="${1:-02:00:00}" \
      --mem="${2:-8G}" \
      --cpus-per-task="${3:-4}" \
      "${@:4}" \
      bash
  }
fi


# -----------------------------------------------------------------------------
# 6. EXTERNAL TOOLS
#    These run after the instant prompt, so their startup cost is hidden.
# -----------------------------------------------------------------------------

# --- zoxide: directory ranking ----------------------------------------------
# `cd` is plain zsh cd. zoxide only runs in the background, recording every
# directory you visit so the `z` picker below can rank them by use.
# --no-cmd skips zoxide's own `z`/`zi` commands so they don't clash with that
# picker. (Swap in `zoxide init --cmd cd zsh` to make cd jump again.)
if command -v zoxide >/dev/null; then
  eval "$(zoxide init zsh --no-cmd)"

  # Fuzzy directory picker ranked by zoxide score (needs fzf too, so it's
  # only defined where both exist, e.g. not on the cluster unless installed).
  # `z` lists everything; `z proj` starts with "proj" typed into the filter.
  # zoxide already lists highest score first, so no --tac here (--tac would put
  # the LEAST-used match on top). --no-sort keeps that score order while filtering.
  if command -v fzf >/dev/null; then
    z() {
      local dir
      dir=$(
        zoxide query --list --score |
          fzf --height 40% --layout reverse --info inline \
              --nth 2.. --no-sort --query "$*" \
              --bind 'enter:become:echo {2..}'
      ) && cd "$dir"
    }
  fi
fi

# --- fzf key bindings -------------------------------------------------------
#   Ctrl-R : fuzzy-search command history
#   Ctrl-T : fuzzy-find a file and insert its path
#   Alt-C  : fuzzy-cd into a subdirectory (needs Option-as-Meta in your terminal)
#   cd **<Tab> : fuzzy-search every folder below here (works after any
#                command: `nvim **<Tab>` searches files)
# Loaded after smart-tab so fzf's Tab handler falls back to smart-tab.
if command -v fzf >/dev/null; then
  # If fd is installed (`brew install fd`), use it for all of the above:
  # much faster, includes hidden folders, and skips .git and anything in
  # .gitignore. These must be defined BEFORE fzf's script is sourced.
  if command -v fd >/dev/null; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
    _fzf_compgen_path() { fd --hidden --follow --exclude .git . "$1"; }
    _fzf_compgen_dir()  { fd --type d --hidden --follow --exclude .git . "$1"; }
  fi

  # Ctrl-T previews file contents; Alt-C shows what's inside the highlighted folder.
  export FZF_CTRL_T_OPTS="--preview 'bat --style=numbers --color=always --line-range :100 {} 2>/dev/null || head -n 100 {}'"
  export FZF_ALT_C_OPTS="--preview 'ls -1p {} | head -50'"

  source <(fzf --zsh)
fi

# --- Claude Code: GitHub token for the GitHub MCP plugin ---------------------
# Passed only to Claude Code instead of exported to every program you run.
# (Doesn't apply when Claude Code is launched from the VS Code extension.)
if command -v gh >/dev/null; then
  claude() {
    GITHUB_PERSONAL_ACCESS_TOKEN="$(gh auth token 2>/dev/null)" command claude "$@"
  }
fi

# --- Conda (lazy-loaded) -----------------------------------------------------
# Conda is set up the first time you type `conda`, not at every shell start.
# This keeps miniconda's python/pip/libraries off PATH until you ask for them.
# Also run once:  conda config --set auto_activate_base false
# Note: running `conda init` again will re-add its own block to this file;
# delete that block if it reappears.
if [[ -x "$HOME/miniconda3/bin/conda" ]]; then
  conda() {
    unfunction conda
    eval "$("$HOME/miniconda3/bin/conda" shell.zsh hook 2>/dev/null)"
    conda "$@"
  }
fi


# -----------------------------------------------------------------------------
# 7. PROMPT (Powerlevel10k)
# -----------------------------------------------------------------------------
if [[ -n "$HOMEBREW_PREFIX" && -r "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme" ]]; then
  source "$HOMEBREW_PREFIX/share/powerlevel10k/powerlevel10k.zsh-theme"

  # Prompt config lives in dotfiles; falls back to ~/.p10k.zsh if missing.
  # Run `p10k configure` to regenerate it.
  if [[ -r ~/.dotfiles/zsh/.p10k.zsh ]]; then
    source ~/.dotfiles/zsh/.p10k.zsh
  elif [[ -r ~/.p10k.zsh ]]; then
    source ~/.p10k.zsh
  fi
fi


# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"
