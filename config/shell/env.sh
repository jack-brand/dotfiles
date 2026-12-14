export PATH="$HOME/.local/bin:$PATH"

export XDG_CONFIG_HOME="$HOME/.config"
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CACHE_HOME="$HOME/.cache"
if command -v flatpak >/dev/null 2>&1; then
    if [[ -d "/var/lib/flatpak/exports/share" ]]; then
        export XDG_DATA_DIRS="/var/lib/flatpak/exports/share:$XDG_DATA_DIRS"
    fi
    if [[ -d "$HOME/.local/share/flatpak/exports/share" ]]; then
        export XDG_DATA_DIRS="$HOME/.local/share/flatpak/exports/share:$XDG_DATA_DIRS"
    fi
fi
export XDG_DATA_DIRS

export EDITOR="nvim"
export LANG="en_ZA.UTF-8"
export PAGER="less"
export MANPAGER="less"
export VISUAL="nvim"

export LESSHISTFILE="$XDG_CACHE_HOME/less_history"
export PYTHON_HISTORY="$XDG_DATA_HOME/python/history"

export WGETRC="$XDG_CONFIG_HOME/wget/wgetrc"
export PYTHONSTARTUP="$XDG_CONFIG_HOME/python/pythonrc"
export PYTHONIOENCODING="utf8"
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"
export _JAVA_OPTIONS=-Djava.util.prefs.userRoot="$XDG_CONFIG_HOME/java"
export _JAVA_AWT_WM_NONREPARENTING=1
export FFMPEG_DATADIR="$XDG_CONFIG_HOME/ffmpeg"

export LESS="--raw-control-chars --quit-if-one-screen --no-init --use-color"

export LESS_TERMCAP_md="$(printf '\e[1;33m' )" # bold -> bold, yellow
export LESS_TERMCAP_so="$(printf '\e[30;43m')" # standout -> black, yellow background
export LESS_TERMCAP_us="$(printf '\e[34m'   )" # underline -> blue
export LESS_TERMCAP_mr="$(printf '\e[7m'    )" # reverse -> reverse
export LESS_TERMCAP_mh="$(printf '\e[2m'    )" # dim -> dim
export LESS_TERMCAP_mb="$(printf '\e[5m'    )" # blink -> blink
 
export LESS_TERMCAP_me="$(printf '\e[0m'    )" # end all
export LESS_TERMCAP_se="$(printf '\e[0m'    )" # end standout
export LESS_TERMCAP_ue="$(printf '\e[0m'    )" # end underline

export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git/*"'
export FZF_DEFAULT_OPTS="--multi --wrap --style minimal --color 16 --height 30%"
# export FZF_DEFAULT_OPTS+="--preview='bat -p --style=numbers --color=always {}'"

latest_version() {
    for path in "$1"/*; do
        printf '%s\n' "${path##*/}"
    done |
    grep -E '^[0-9]+(\.[0-9]+)+$' |
    sort -V |
    tail -n 1
}

# LHAPDF
if [[ -d "$HOME/.local/opt/lhapdf" ]]; then
    LHAPDF_VER=$(latest_version "$HOME/.local/opt/lhapdf")
    if [[ -d "$HOME/hep/lhapdf/$LHAPDF_VER/bin" ]]; then
        export PATH="$PATH:$HOME/.local/opt/lhapdf/$LHAPDF_VER/bin"
        if command -v lhapdf-config &>/dev/null; then
            export LHAPDF_DATA_PATH="$(lhapdf-config --datadir)"
            export LHAPDF_DATADIR="$(lhapdf-config --datadir)"
        fi
    fi
fi

# Pythia
if [[ -d "$HOME/.local/opt/pythia" ]]; then
    PYTHIA_VER=$(latest_version "$HOME/.local/opt/pythia")
    if [[ -d "$HOME/.local/opt/pythia/$PYTHIA_VER/bin" ]]; then
        export PATH="$PATH:$HOME/.local/opt/pythia/$PYTHIA_VER/bin"
        if command -v pythia8-config &>/dev/null; then
            export PYTHIA8="$(pythia8-config --prefix)"
        fi
    fi
fi

# Homebrew
if [[ "$(uname)" == "Darwin" ]]; then
    case "$(uname -m)" in
        "arm64")
            BREWDIR="/opt/homebrew"
            ;;
        "x86_64")
            BREWDIR="/usr/local"
            ;;
        *)
            echo "ERROR: ${(%):-%N} : \`uname -m\` is neither arm64 nor x86_64"
            exit 1
            ;;
    esac

    if [[ -d "$BREWDIR/opt/vim/bin" ]]; then
        export PATH="$BREWDIR/opt/vim/bin:$PATH"
    fi

    if [[ -d "$BREWDIR/opt/llvm/bin" ]]; then
        export PATH="$BREWDIR/opt/llvm/bin:$PATH"
    fi

    if [[ -d "/Applications/Wolfram.app/Contents/MacOS" ]]; then
        export PATH="$PATH:/Applications/Wolfram.app/Contents/MacOS"
    fi
fi

if [[ "$(uname)" == "Linux" ]]; then
    BREWDIR="/home/linuxbrew/.linuxbrew"
fi

if [[ -x "$BREWDIR/bin/brew" ]]; then
    eval "$("$BREWDIR/bin/brew" shellenv)"
    export HOMEBREW_NO_AUTO_UPDATE=1
    export HOMEBREW_NO_ANALYTICS=1
fi

# Python
if ! command -v python &>/dev/null; then
    PYTHON="$(command -v python3)"
    if [[ -n "$PYTHON" ]]; then
        PYTHON_DIR="$(dirname "$PYTHON")"
        ln -sf "$PYTHON" "$PYTHON_DIR/python"
    fi
fi

# Rust
if [[ -d "$HOME/.local/share/cargo/bin" ]]; then
    export PATH="$PATH:$HOME/.local/share/cargo/bin"
fi
if [[ -f "$HOME/.cargo/env" ]]; then
    source "$HOME/.cargo/env"
fi
