# ***********************************************************************************************
#                                      THE EAGLE'S .ZSHRC
# ENVIRONMENT:     ARCH LINUX
#                  HYPRLAND
#
# REQUIRED:
#   zoxide, eza, lazygit, gcc, g++, neovim
#   zsh-vi-mode, fzf, fzf-tab, powerlevel10k
#   zsh-syntax-highlighting, zsh-autosuggestions
#
# OPTIONAL:
#   bat             - File previews (falls back to eza)
#   wl-clipboard    - Wayland clipboard for Zsh Vi Mode
# ***********************************************************************************************


# ===============================================================================================
# POWERLEVEL10K INSTANT PROMPT
# ===============================================================================================

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi


# ===============================================================================================
# POWERLEVEL10K
# ===============================================================================================

if [[ -r /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme ]]; then
    source /usr/share/zsh-theme-powerlevel10k/powerlevel10k.zsh-theme
fi

[[ -r "$HOME/.p10k.zsh" ]] && source "$HOME/.p10k.zsh"


# ===============================================================================================
# HISTORY CONFIGURATION
# ===============================================================================================

HISTFILE="$HOME/.zsh_history"
HISTSIZE=60000
SAVEHIST=50000

setopt EXTENDED_HISTORY
setopt INC_APPEND_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS


# ===============================================================================================
# SHELL OPTIONS
# ===============================================================================================

setopt autocd
setopt numericglobsort
setopt interactivecomments
setopt nonomatch

PROMPT_EOL_MARK=""
TIMEFMT=$'\nreal\t%E\nuser\t%U\nsys\t%S\ncpu\t%P'


# ===============================================================================================
# COMPLETION CONFIGURATION
# ===============================================================================================

# Completion styles must be configured before compinit.

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' completer _expand _complete
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' menu no

zstyle ':completion:*' list-prompt '%SAt %p: Hit TAB for more, or the character to insert%s'
zstyle ':completion:*' select-prompt '%SScrolling active: current selection at %p%s'

zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

# Use LS_COLORS when available.
if [[ -n ${LS_COLORS-} ]]; then
    zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
fi

# Store completion cache in XDG cache directory.
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
command mkdir -p -- "$ZSH_CACHE_DIR"

autoload -Uz compinit

# -d: explicitly use our custom completion dump.
# -i: silently ignore insecure completion files/directories.
compinit -i -d "$ZSH_CACHE_DIR/.zcompdump-$ZSH_VERSION"


# ===============================================================================================
# ENVIRONMENT VARIABLES
# ===============================================================================================

export EDITOR=nvim
export VISUAL=nvim
export MOZ_DISABLE_RDD_SANDBOX=1                 # Helps NVIDIA hardware decoding


# ===============================================================================================
# ALIASES
# ===============================================================================================

# -------------------------------- EZA --------------------------------

alias l='eza -s=name --group-directories-first'
alias ls='eza -s=name --icons --group-directories-first'
alias ll='eza -l -s=name --icons --group-directories-first'
alias la='eza -A -s=name --icons --group-directories-first'
alias lla='eza -la -s=name --icons --group-directories-first'

alias lt='eza -s=name --tree --icons --group-directories-first'
alias l2='eza -s=name --tree --icons --level=2 --group-directories-first'


# -------------------------------- MISC --------------------------------

alias lg='lazygit'

alias dbc='gcc -g3 -O0 -o .out '
alias dbx='g++ -std=c++20 -g3 -O0 -o .out '


# ===============================================================================================
# ZOXIDE
# ===============================================================================================

if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
fi


# ===============================================================================================
# FZF COMPLETION
# ===============================================================================================

# Load FZF completion before fzf-tab so fzf-tab can wrap its Tab binding.

if [[ -r /usr/share/fzf/completion.zsh ]]; then
    source /usr/share/fzf/completion.zsh
fi


# ===============================================================================================
# FZF-TAB
# ===============================================================================================

if [[ -r /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh ]]; then
    source /usr/share/zsh/plugins/fzf-tab/fzf-tab.plugin.zsh

    # Preview directories when completing cd.
    zstyle ':fzf-tab:complete:cd:*' fzf-preview \
        'eza -1 --icons --color=always -- "$realpath" 2>/dev/null'

    # Preview files with bat; fall back to eza.
    zstyle ':fzf-tab:complete:*:*' fzf-preview \
        'bat --color=always --style=numbers --line-range=:500 -- "$realpath" 2>/dev/null || eza -1 --icons --color=always -- "$realpath" 2>/dev/null'

    # FZF interface.
    zstyle ':fzf-tab:*' fzf-flags \
        --height=50% \
        --border=rounded \
        --layout=reverse \
        --color=header:italic
fi


# ===============================================================================================
# ZSH AUTOSUGGESTIONS
# ===============================================================================================

if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
    ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#999'
    source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi


# ===============================================================================================
# ZSH VI MODE
# ===============================================================================================

if [[ -r /usr/share/zsh/plugins/zsh-vi-mode/zsh-vi-mode.plugin.zsh ]]; then

    # Configure Zsh Vi Mode before loading it.
    function zvm_config() {
        ZVM_SYSTEM_CLIPBOARD_ENABLED=true
        ZVM_CLIPBOARD_COPY_CMD='wl-copy'
        ZVM_CLIPBOARD_PASTE_CMD='wl-paste'

        ZVM_VI_INSERT_ESCAPE_BINDKEY=jj
    }


    # Load FZF keybindings after Zsh Vi Mode initializes.
    function zvm_after_init() {
        if [[ -r /usr/share/fzf/key-bindings.zsh ]]; then
            source /usr/share/fzf/key-bindings.zsh
        fi
    }


    # Restore custom bindings after Zsh Vi Mode loads its lazy keybindings.
    function zvm_after_lazy_keybindings() {
        local keymap

        # Keep fzf-tab on TAB in insert mode.
        if (( $+widgets[fzf-tab-complete] )); then
            zvm_bindkey viins '^I' fzf-tab-complete
        fi

        # Restore FZF shortcuts in insert and normal modes.
        for keymap in viins vicmd; do

            if (( $+widgets[fzf-history-widget] )); then
                zvm_bindkey "$keymap" '^R' fzf-history-widget
            fi

            if (( $+widgets[fzf-file-widget] )); then
                zvm_bindkey "$keymap" '^T' fzf-file-widget
            fi

            if (( $+widgets[fzf-cd-widget] )); then
                zvm_bindkey "$keymap" $'\ec' fzf-cd-widget
            fi

            # F1: Accept and execute autosuggestion.
            if (( $+widgets[autosuggest-execute] )); then
                zvm_bindkey "$keymap" $'\eOP' autosuggest-execute
            fi

            # F2: Accept autosuggestion without executing.
            if (( $+widgets[autosuggest-accept] )); then
                zvm_bindkey "$keymap" $'\eOQ' autosuggest-accept
            fi

        done
    }


    # Initialize immediately so later plugins can wrap the widgets correctly.
    ZVM_INIT_MODE=sourcing

    source /usr/share/zsh/plugins/zsh-vi-mode/zsh-vi-mode.plugin.zsh
fi


# ===============================================================================================
# ZSH SYNTAX HIGHLIGHTING
# MUST BE SOURCED LAST
# ===============================================================================================

if [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
    source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi


# ===============================================================================================
# END OF .ZSHRC
# ===============================================================================================

