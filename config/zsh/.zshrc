mkdir -p "$XDG_CACHE_HOME/zsh"

# Modules

autoload -Uz compinit
compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
autoload -Uz colors && colors
autoload -Uz zmv
autoload -Uz vcs_info
autoload -Uz add-zsh-hook
add-zsh-hook precmd vcs_info


# History

HISTFILE="$XDG_CACHE_HOME/zsh/zsh_history"
HISTCONTROL=ignoreboth
HISTSIZE=5000
SAVEHIST=5000


# Options

setopt append_history  # history: append instead of overwrite
setopt inc_append_history  # history: append when commands are executed
setopt share_history  # history: share across sessions
setopt histignorealldups  # history: don't append duplicates
unsetopt correct_all
setopt interactive_comments  # allow comments in shell
setopt auto_param_slash  # completion: append '/' to instead of ' '
setopt no_case_glob no_case_match  # completion: case insensitive
setopt prompt_subst  # prompt: 
unsetopt prompt_sp  # prompt: don't automatically clean lines
setopt globdots  # include dotfiles
setopt extended_glob  # match '~', '#', and '^'
stty stop undef # disable accidental <ctrl>+s

zstyle ":completion:*" menu no  # completion: menu is unnecessary because of fzf-tab
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS} ma=0\;33  # completion: colorize menu
zstyle ':completion:*' squeeze-slashes false # completion: allow /*/ expansion

zstyle ':vcs_info:git:*' formats '%b'
zstyle ':vcs_info:git:*' actionformats '%b|%a'


# Plugins

ZPLUGDIR="$XDG_DATA_HOME/zsh"

source "$ZPLUGDIR/fzf-tab/fzf-tab.zsh"

source "$ZPLUGDIR/zsh-autosuggestions/zsh-autosuggestions.zsh"
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=243"
bindkey '^W' autosuggest-accept

source "$ZPLUGDIR/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

source "$ZPLUGDIR/zsh-history-substring-search/zsh-history-substring-search.zsh"
HISTORY_SUBSTRING_SEARCH_ENSURE_UNIQUE=1
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_FOUND=(bg=8)
HISTORY_SUBSTRING_SEARCH_HIGHLIGHT_NOT_FOUND=(bg=1)
bindkey '^k' history-substring-search-up
bindkey '^j' history-substring-search-down


# Keybinds

bindkey '^a' beginning-of-line
bindkey '^e' end-of-line
bindkey '^b' backward-word
bindkey '^w' forward-word
bindkey '^h' backward-kill-word


# Prompt

# reset: "%f"
# red: "%F{1}"
# green: "%F{2}"
# blue: "%F{4}"
# magenta: "%F{5}"
# cyan: "%F{6}"
# brightblack: "%F{8}"

VIRTUAL_ENV_DISABLE_PROMPT=1

PS1=$'\n'

# (venv)
PS1+='${VIRTUAL_ENV:+(}%F{8}${VIRTUAL_ENV:+${VIRTUAL_ENV:t}}%f${VIRTUAL_ENV:+) }'

# [dir]
PS1+="[%~]"

# git_branch
#PS1+='$(branch=$(git rev-parse --abbrev-ref HEAD 2>/dev/null); [[ -n $branch ]] && echo " %F{6}$branch%f")'
PS1+='$([[ -n ${vcs_info_msg_0_} ]] && echo " (%F{6}${vcs_info_msg_0_}%f)")'

PS1+=$'\n'

# user@host
#PS1+="\u@\h "

# prompt_char
PS1+='%F{2}%#%f '


# External programs

# if command -v zoxide &>/dev/null; then
#     zoxide() {
#         unfunction zoxide
#         eval "$(command zoxide init zsh)"
#         command zoxide "$@"
#     }
# fi

if command -v direnv &>/dev/null; then
    eval "$(direnv hook zsh)"
fi


# Aliases

source "$XDG_CONFIG_HOME/shell/aliases.sh"

