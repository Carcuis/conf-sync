# If you come from bash you might have to change your $PATH.
function add-path() {
    local _path=$1
    [[ -d $_path ]] && [[ $PATH != *$_path* ]] && export PATH=$_path:$PATH
}
_path_list=(
    $HOME/.local/bin
    $HOME/.cargo/bin
    $HOME/.fzf/bin
    /home/linuxbrew/.linuxbrew/opt/python3/libexec/bin
    /home/linuxbrew/.linuxbrew/bin
    $HOME/dev/miniconda3/condabin
    /usr/games
    /usr/sbin
    /usr/local/bin
)
for _path in ${_path_list[@]}; do
    add-path $_path
done
unset _path_list _path

[[ -n $YAZI_SHELL ]] && unset YAZI_SHELL \
    || fortune | cowsay -f moose -W $(($(tput cols)-3<80?$(tput cols)-3:80)) | lolcat

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
# ZSH_THEME="robbyrussell"
# ZSH_THEME="agnoster"
ZSH_THEME="powerlevel10k/powerlevel10k"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
if ! [[ "$OSTYPE" =~ android ]]; then
    CMD_NOT_FOUND="command-not-found"
fi
plugins=(
    autoupdate
    brew
    colored-man-pages
    conda-zsh-completion
    docker
    docker-compose
    dotenv
    git
    python
    tailscale
    tmux
    uv
    z
    zsh-syntax-highlighting
    zsh-autosuggestions
    zsh-completions
    $CMD_NOT_FOUND
)

export ZSH_COMPDUMP=$ZSH/cache/.zcompdump-$HOST
export PYTHON_AUTO_VRUN=true
export UPDATE_ZSH_DAYS=9999
ZSH_CUSTOM_AUTOUPDATE_QUIET=true

source $ZSH/oh-my-zsh.sh

# zsh-completion @ref: https://github.com/zsh-users/zsh-completions/issues/603#issuecomment-967116106
autoload -U compinit && compinit

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# ================================
# ==== the bellow is cui_pref ====
# ================================

# keybindings
bindkey "^[[1;5C" forward-word
bindkey "^[[1;3C" forward-word
bindkey "^[[1;5D" backward-word
bindkey "^[[1;3D" backward-word
_run_yazi() { yazi </dev/tty; zle reset-prompt } && zle -N _run_yazi && bindkey "^[y" _run_yazi
_run_nvim() { nvim </dev/tty; zle reset-prompt } && zle -N _run_nvim && bindkey "^[n" _run_nvim

# set editor
if command -v nvim > /dev/null; then
    export EDITOR=nvim
elif command -v vim > /dev/null; then
    export EDITOR=vim
elif command -v vi > /dev/null; then
    export EDITOR=vi
fi

# system detection
function detect_system() {
    local _uname_a=$(uname -a)

    case $SYSTEM in
        Cluster|STB) return ;;
    esac

    if [[ $_uname_a =~ Microsoft ]]; then
        SYSTEM="WSL1"
    elif [[ $_uname_a =~ WSL2 ]]; then
        SYSTEM="WSL2"
    elif [[ $_uname_a =~ [0-9\.]+-ophub ]]; then
        SYSTEM="STB"
    elif [[ -n $CODESPACE_NAME ]]; then
        SYSTEM="Codespace"
    elif [[ "$OSTYPE" =~ ^darwin ]]; then
        SYSTEM="Darwin"
    elif [[ "$OSTYPE" =~ android ]]; then
        SYSTEM="Android"
    elif [[ "$OSTYPE" =~ ^linux ]]; then
        SYSTEM="Linux"
    else
        SYSTEM="Unknown"
    fi
}
detect_system

# remove duplicate dir in $PATH
function remove_duplicate_path() {
    local old_path=$PATH
    local new_path=""
    local path_element

    for path_element in ${(s/:/)old_path}; do
        if [[ ":$new_path:" != *":$path_element:"* ]]; then
            new_path+="$path_element:"
        fi
    done

    # Remove the trailing colon
    new_path=${new_path%:}

    export PATH=$new_path
}

# proxy env settings
function set_proxy() {
    export http_proxy=$1
    export https_proxy=$1
    export all_proxy=$1
    export _PROXY_PORT=$(echo $1 | awk -F: '{print $3}')
}
function unset_proxy() {
    unset http_proxy
    unset https_proxy
    unset all_proxy
    unset HTTP_PROXY
    unset HTTPS_PROXY
    unset ALL_PROXY
    unset _PROXY_PORT
}

# web connection detection
function web_detection() {
    local web_list=(
        "https://www.baidu.com"
        "https://www.google.com"
        "https://github.com"
    )

    for i in $web_list
    do
        echo -n "[TEST] $i ... "
        local status_code=0
        status_code="$(curl -I --max-time 5 $i 2>/dev/null | grep "HTTP" | sed -n '$p' | cut -d ' ' -f 2; exit ${pipestatus[1]})"
        local exit_code=$?
        if [[ $exit_code == 0 && $status_code == 200 ]]; then
            echo -e "\033[1;32mOK\033[0m"
        elif [[ $exit_code == 28 ]]; then
            echo -e "\033[1;33mTIMEOUT\033[0m"
        else
            echo -e "\033[1;31mFAIL($([[ $exit_code != 0 ]] && echo $exit_code || echo $status_code))\033[0m"
        fi
    done
}

# weather forecast
function weather_forecast() {
    curl wttr.in/$1\?lang=zh
}

# search files by rg
function rgf() {
    [[ ! -x "$(command -v rg)" ]] && echo "Error: ripgrep not found." && return 1
    [[ -z $1 ]] && echo "Usage: rgf <pattern> [glob=!.git]" && return
    rg --files --hidden --sort-files --glob ${2:-"!.git"} | rg --pcre2 $1
}

# auto choose gdu or gdu-go and ignore /mnt in WSL
function gdu() {
    local _cmd
    if command -v "gdu-go" > /dev/null; then
        _cmd="gdu-go"
    elif command -v "gdu" > /dev/null; then
        _cmd="gdu"
    else
        echo "Error: gdu or gdu-go not found."
        return 1
    fi

    if [[ $SYSTEM =~ "WSL[12]" ]]; then
        command "$_cmd" --ignore-dirs "/mnt" $@
    else
        command "$_cmd" $@
    fi
}

# list colors
function lsc() {
    for i in {0..255}; do
        print -Pn "%K{$i}  %k%F{$i}${(l:3::0:)i}%f " ${${(M)$((i%6)):#3}:+$'\n'}
    done
}

# watch CPU iowait
function iow() {
    local interval=${1:-1}
    trap 'echo; return 0' INT
    while true; do
        echo -ne "\r$(top -b -n 1 | grep -P '^(%Cpu|\d+%cpu)')"
        sleep $interval
    done
}

# switch ssh ProxyJump
function pjp() {
    local host_or_action="$1"
    local ssh_config="$HOME/.ssh/config"

    if [[ ! -f "$ssh_config" ]]; then
        echo "SSH config file not found: $ssh_config" >&2
        return 1
    fi

    local all_hosts
    all_hosts=$(grep -E '^[[:space:]]*#?[[:space:]]*ProxyJump[[:space:]]+' "$ssh_config" \
                | sed -E 's/^[[:space:]]*#?[[:space:]]*ProxyJump[[:space:]]+//' )
    local active_host="none"
    active_host=$(grep -E '^[[:space:]]*ProxyJump[[:space:]]+' "$ssh_config" \
                  | sed -E 's/^[[:space:]]*ProxyJump[[:space:]]+//' \
                  | head -n1)
    [[ -z "$active_host" ]] && active_host="none"

    if [[ -z "$host_or_action" ]]; then
        echo "Current ProxyJump: $active_host"
        return 0
    fi

    if [[ "$host_or_action" =~ ^(off|disable|none)$ ]]; then
        sed -E -i 's/^([[:space:]]*)ProxyJump[[:space:]]+([^[:space:]]+)/\1# ProxyJump \2/' "$ssh_config"
        echo "Disabled all ProxyJump entries."
        return 0
    fi

    local found=0
    while IFS= read -r h; do
        [[ -z "$h" ]] && continue
        if [[ "$h" == "$host_or_action" ]]; then
            found=1
            break
        fi
    done <<< "$all_hosts"

    if [[ $found -eq 0 ]]; then
        echo "Host '$host_or_action' does not exist in ProxyJump entries."
        return 1
    fi

    sed -E -i "s/^([[:space:]]*)ProxyJump[[:space:]]+([^[:space:]]+)/\1# ProxyJump \2/" "$ssh_config"
    sed -E -i "s/^([[:space:]]*)# ProxyJump[[:space:]]+$host_or_action/\1ProxyJump $host_or_action/" "$ssh_config"

    echo "Activated ProxyJump: $host_or_action"
}

# patch dotenv plugin to use `source` instead of `_parse_dotenv_content`
() {
  local body
  body="${functions[source_env]}"
  [[ -n "$body" ]] || return 1

  local old_pipe=$'\t\t_parse_dotenv_content "$content"'
  local new_pipe=$'\t\tsource /dev/stdin <<< "$content"'

  local old_file=$'\tparse_dotenv "$ZSH_DOTENV_FILE"'
  local new_file=$'\tsource "$ZSH_DOTENV_FILE"'

  [[ "$body" == *"$old_pipe"* ]] || {
    print -u2 'patch_dotenv_source_env: pipe branch not found'
    return 1
  }

  [[ "$body" == *"$old_file"* ]] || {
    print -u2 'patch_dotenv_source_env: file branch not found'
    return 1
  }

  body="${body/$old_pipe/$new_pipe}"
  body="${body/$old_file/$new_file}"

  functions[source_env]="$body"
}
source_env

# ================================
# ============ alias =============
# ================================

if command -v eza > /dev/null; then
    alias ls='eza --hyperlink --icons=auto'
    alias la='eza --hyperlink --icons=auto -a'
    alias lag='eza --hyperlink --icons=auto -a --git-ignore'
    alias ll='eza --hyperlink --icons=auto -aghHlM --git'
    alias llg='eza --hyperlink --icons=auto -aghHlM --git --git-ignore'
    alias llt='eza --hyperlink --icons=auto -aghHlM --git --git-ignore -T -L3'
elif command -v exa > /dev/null; then
    alias ls='exa --icons'
    alias la='exa -a --icons'
    alias ll='exa -aabghHl --icons'
else
    alias ll='ls -alF'
    alias la='ls -AF'
    alias l='ls -CF'
fi
alias lsp='echo ${PATH//:/\\n} | column'
alias zshc="$EDITOR ~/.zshrc"
alias vimc="$EDITOR ~/.vimrc"
alias src='exec zsh'
alias vif='vifm'
alias gvi='gvim'
alias nvi='nvim'
alias nvid='neovide'
alias lvi='NVIM_APPNAME=lazyvim nvim'
alias al='la'
alias lg='lazygit'
alias lzd='lazydocker'
alias pp='ptpython'
alias px='set_proxy http://127.0.0.1:10809'
alias upx=unset_proxy
alias wd=web_detection
alias wtr=weather_forecast
alias histc="$EDITOR ~/.zsh_history"
alias ktc="$EDITOR ~/.config/kitty/kitty.conf"
alias ff='fastfetch'
alias of='onefetch'
alias yz='yazi'
alias tm='tmux'

if [[ $SYSTEM =~ "WSL[12]" ]]; then
    function wtw() {
        sed -e "s/\(.:\)/\/mnt\/\L\0/g" -e 's/\\/\//g' -e 's/://' <<< $1
    }

    function wsl_get_proxy_server() {
        local server
        if [[ $SYSTEM == "WSL1" ]]; then
            server="127.0.0.1"
        else
            server=$(ip route show | grep -i default | awk '{print $3}')
        fi
        echo $server
    }

    function wsl_get_proxy_port() {
        local port=$(/mnt/c/Windows/system32/reg.exe query \
            "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings" \
            /v ProxyServer | sed -n 3p | awk -F: 'BEGIN{RS="\r\n"}{print $2}')
        echo $port
    }

    function wsl_has_windows_ie_proxy() {
        local has_ie_proxy=$(/mnt/c/Windows/system32/reg.exe query \
            "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Internet Settings" \
            /v ProxyEnable | sed -n 3p | awk 'BEGIN{RS="\r\n"}{print $3}')
        if [[ $has_ie_proxy == 0x1 ]]; then
            return 0
        else
            return 1
        fi
    }

    function detect_and_set_proxy() {
        if wsl_has_windows_ie_proxy; then
            set_proxy http://$(wsl_get_proxy_server):$(wsl_get_proxy_port)
        fi
    }
    detect_and_set_proxy

    function x410() {
        case $1 in
            ""|enable)
                [[ -n $_old_display ]] && echo "Already set DISPLAY=$DISPLAY for X410." && return
                export _old_display=$DISPLAY
                export DISPLAY=$(wsl_get_proxy_server):0.0
                echo "Set DISPLAY=$DISPLAY for X410."
                ;;
            disable)
                [[ -z $_old_display ]] && echo "Error: DISPLAY is not set for X410." && return 1
                export DISPLAY=$_old_display
                unset _old_display
                echo "Reset DISPLAY=$DISPLAY."
                ;;
            *)
                echo "Usage: x410 <enable|disable>"
                echo "    Set DISPLAY for X410."
                return 1
                ;;
        esac
    }
    function _x410() {
        local commands=(enable disable)
        _arguments '1: :_values "command" $commands'
    }
    compdef _x410 x410

    alias sshon='sudo service ssh start'
    alias sshoff='sudo service ssh stop'
    alias clp='clip.exe'
    alias adb='adb.exe'
    alias fastboot='fastboot.exe'
    alias o='explorer'
    alias o.='explorer .'
    alias no='nautilus'
    alias no.='nautilus .'
    alias px="set_proxy http://$(wsl_get_proxy_server):$(wsl_get_proxy_port)"
    alias nvid='neovide.exe --wsl'

    if [[ $SYSTEM == "WSL1" ]]; then
        alias x='export DISPLAY=:0.0'
    fi
elif [[ $SYSTEM == "Android" ]]; then
    unalias ktc
    alias tchroot='termux-chroot'
    alias chcolor='/data/data/com.termux/files/home/.termux/colors.sh'
    alias chfont='/data/data/com.termux/files/home/.termux/fonts.sh'
    alias termc='vim ~/.termux/termux.properties'
    alias ubuntu2004='~/ubuntu/2004/start-ubuntu20.sh'
elif [[ $SYSTEM == "Linux" ]]; then
    alias o='nautilus'
    alias o.='nautilus .'
elif [[ $SYSTEM == "Darwin" ]]; then
    alias sshon='sudo launchctl load -w /System/Library/LaunchDaemons/ssh.plist'
    alias sshoff='sudo launchctl unload -w /System/Library/LaunchDaemons/ssh.plist'
    alias fixroot='sudo mount -uw /'
    alias fix='xattr -d com.apple.FinderInfo'
    alias o='open'
    alias o.='open .'
    alias px='set_proxy http://127.0.0.1:1087'
elif [[ $SYSTEM == "Cluster" ]]; then
    function tmux_cui() {
        if [[ -n "$@" ]]; then
            command tmux -L cui "$@"
            return $?
        fi
        local -a tmux_cmd
        tmux_cmd=(command tmux -L cui)
        if ! $tmux_cmd attach 2>/dev/null; then
            $tmux_cmd new-session
        fi
    }
    alias tm=tmux_cui
fi

# ================================
# ============= env ==============
# ================================

if [[ $SYSTEM =~ "WSL[12]" ]]; then
    if [[ $SYSTEM == "WSL1" ]]; then
        export DISPLAY=127.0.0.1:0.0
    fi
    export GTK_THEME=Adwaita:dark

    # autostart ssh-agent - deprecated, use Github CLI instead
    # if [ -z "$SSH_AUTH_SOCK" ] ; then
    #     eval `ssh-agent -s` > /dev/null
    #     ssh-add ~/.ssh/github > /dev/null 2>&1
    # fi

    [[ -d "$HOME/.local/bin/" ]] || mkdir -p "$HOME/.local/bin/"

    local cmd_windows="/mnt/c/Windows/System32/cmd.exe"
    local cmd="$HOME/.local/bin/cmd.exe"
    [[ -f "$cmd" ]] || ln -s $cmd_windows $cmd
    unset cmd

    local explorer="$HOME/.local/bin/explorer"
    [[ -f "$explorer" ]] || ln -s "/mnt/c/Windows/explorer.exe" "$explorer"
    unset explorer

    export BROWSER="$HOME/.local/bin/msedge"
    [[ -f "$BROWSER" ]] || ln -s "/mnt/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" "$BROWSER"

    local win32yank_wsl="$HOME/.local/bin/win32yank.exe"
    if [[ ! -f $win32yank_wsl ]]; then
        local win32yank_windows=$(wtw $($cmd_windows /c "where win32yank" 2>&1 | tail -n 1 | tr -d '\r'))
        [[ -f $win32yank_windows ]] && ln -s $win32yank_windows $win32yank_wsl
    fi
    unset win32yank_wsl win32yank_windows cmd_windows

elif [[ $SYSTEM == "Android" ]]; then
    if [ ! $XDG_RUNTIME_DIR ]; then
        export XDG_RUNTIME_DIR=/data/data/com.termux/files/usr/tmp/runtime/
    fi
    export UV_LINK_MODE=copy
elif [[ $SYSTEM == "Linux" ]]; then
    # === ROS ===
    # alias src-ros-env='source /opt/ros/melodic/setup.zsh'

    # === OpenVINO ===
    # alias src-openvino-env='source /opt/intel/openvino/bin/setupvars.sh'

elif [[ $SYSTEM == "Darwin" ]]; then
elif [[ $SYSTEM == "Cluster" ]]; then
    export TMUX_USER=cui
fi

# === Powerlevel10k ===
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
ZLE_RPROMPT_INDENT=0
POWERLEVEL9K_TIME_FORMAT=%D{%H:%M}
POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS+=(
    node_version          # node.js version
    go_version            # go version (https://golang.org)
    rust_version          # rustc version (https://www.rust-lang.org)
    package               # name@version from package.json (https://docs.npmjs.com/files/package.json)
    battery               # internal battery
    custom_host_identifier
    custom_proxy
)
POWERLEVEL9K_ANACONDA_CONTENT_EXPANSION='${${${${CONDA_PROMPT_MODIFIER#\(}% }%\)}:-${CONDA_DEFAULT_ENV}} ${P9K_ANACONDA_PYTHON_VERSION}'
POWERLEVEL9K_ANACONDA_VISUAL_IDENTIFIER_EXPANSION=''
POWERLEVEL9K_VIRTUALENV_VISUAL_IDENTIFIER_EXPANSION='${$(python --version):7} '
POWERLEVEL9K_BATTERY_STAGES=''
POWERLEVEL9K_YAZI_VISUAL_IDENTIFIER_EXPANSION='󰇥'

# host identifier
if [[ $SYSTEM =~ "WSL." ]]; then
    _HOST_NAME="$(grep "VERSION=" /etc/os-release | awk -F'[ "]' '{print $2}')"
    case "$(grep "^ID=" /etc/os-release | awk -F= '{print $2}')" in
        ubuntu) _HOST_ICON=" " ;;
        debian) _HOST_ICON=" " ;;
        kali) _HOST_ICON=" " ;;
        arch) _HOST_ICON=" " ;;
        *) _HOST_ICON=" " ;;
    esac
    POWERLEVEL9K_CUSTOM_HOST_IDENTIFIER_FOREGROUND=172
elif [[ $SYSTEM == "Android" ]]; then
    _HOST_NAME="$(getprop ro.product.model)"
    _HOST_ICON=" "
    POWERLEVEL9K_CUSTOM_HOST_IDENTIFIER_FOREGROUND=34
elif [[ $SYSTEM == "Codespace" ]]; then
    _HOST_NAME=""
    _HOST_ICON=""
    POWERLEVEL9K_CUSTOM_HOST_IDENTIFIER_FOREGROUND=75
fi
function _host_identifier() {
    echo "${_HOST_NAME}${_HOST_ICON}"
}
POWERLEVEL9K_CUSTOM_HOST_IDENTIFIER="_host_identifier"
[[ $SYSTEM == "Android" ]] && [[ -z $SSH_CONNECTION ]] && unset POWERLEVEL9K_CUSTOM_HOST_IDENTIFIER

# proxy
function _proxy() {
    [[ -n $_PROXY_PORT ]] && echo ""
}
POWERLEVEL9K_CUSTOM_PROXY_FOREGROUND=31
POWERLEVEL9K_CUSTOM_PROXY="_proxy"

# === Homebrew ===
export HOMEBREW_NO_ASK=true

# === tmux ===
export TMUX_TITLE_HOST=${_HOST_NAME:-$HOST}
export TMUX_HOST_NAME=${$(_host_identifier):-$HOST}
[[ $SYSTEM =~ ^(Android|STB)$ ]] && export TMUX_STATUS_NO_NET=1 TMUX_STATUS_NO_CPU=1

# === fzf ===
if command -v fzf > /dev/null; then
    source <(fzf --zsh)
    _FZF_OPTS='
        --color=fg:-1,fg+:#d0d0d0,bg:-1,bg+:#2b2b2b
        --color=hl:#5f87af,hl+:#5fd7ff,info:#afaf87,marker:#87ff00
        --color=prompt:#d7005f,spinner:#af5fff,pointer:#af5fff,header:#87afaf
        --color=border:#262626,label:#aeaeae,query:#d9d9d9
        --bind=ctrl-b:preview-page-up,ctrl-f:preview-page-down
        --preview-window="border-rounded" --prompt=" " --marker="◆" --pointer=" "
        --separator="─" --scrollbar="│" --layout="reverse"'
    export FZF_DEFAULT_OPTS=$_FZF_OPTS'
        --preview="fzf-preview.sh {}"'
    export FZF_CTRL_R_OPTS=$_FZF_OPTS'
        --preview="echo {2..} | bat --color=always --wrap=character --terminal-width=$FZF_PREVIEW_COLUMNS -pl zsh"'
    if command -v eza > /dev/null; then
        export FZF_ALT_C_OPTS=$_FZF_OPTS'
            --preview="eza --hyperlink --icons=auto -a1 --git --color=always {}"'
    else
        export FZF_ALT_C_OPTS=$_FZF_OPTS'
            --preview="ls -A1F --color=always {}"'
    fi
    unset _FZF_OPTS
fi

# === Java ===
if command -v java > /dev/null; then
    [[ -d $JAVA_HOME ]] || export JAVA_HOME=$(realpath $(command -v java) | sed "s|/bin/java||" | sed "s|/jre||")
fi

# === Python ===
# do not use system python in uv
[[ $SYSTEM != "Android" ]] && export UV_MANAGED_PYTHON=1

function cdhk() {
    if ! command -v conda > /dev/null; then
        echo "Error: conda not found."
        return 1
    fi
    if [ -n "$VIRTUAL_ENV" ]; then
        deactivate
    fi
    local conda_setup="$(conda 'shell.zsh' 'hook' 2> /dev/null)"
    if [ $? -eq 0 ]; then
        eval "$conda_setup"
        remove_duplicate_path
    else
        echo "Error: conda setup failed."
        return 1
    fi
}

# get conda envs from environments.txt rather than `conda env list`
function get_conda_envs() {
    local envs_file="${1:-$HOME/.conda/environments.txt}"
    [[ -f $envs_file ]] || return 1

    local base_dir=$(head -n 1 $envs_file)
    echo "base $base_dir"
    tail -n +2 $envs_file | while read line; do
        local env_name=$(basename $line)
        echo "$env_name $line"
    done
}

# re-define func in python plugin to support uv, venv and conda
eval "$(typeset -f vrun | sed 's/^vrun/activate_venv/')"
function vrun() {
    local name="${1:-}"

    if [[ -z $name ]]; then
        auto_vrun
        return $?
    fi

    if [[ -n $name && -f "$name/bin/activate" ]]; then
        activate_venv "$name"
        return $?
    fi

    if ! command -v conda > /dev/null || ! get_conda_envs | grep -q "^${name} " ; then
        echo "Error: could not find virtual environment $name."
        return 1
    fi

    [[ -z "$VIRTUAL_ENV" ]] || deactivate || return $?

    local no_conda_before=false
    if [[ -z "$CONDA_EXE" ]]; then
        no_conda_before=true
        cdhk || return $?
    fi

    if [[ $name == "base" ]] && [[ $no_conda_before == true ]]; then
        echo "Activated conda environment base"
    elif [[ $name == $CONDA_DEFAULT_ENV ]]; then
        echo "Already activated conda environment $name"
    else
        [[ -z "$CONDA_DEFAULT_ENV" ]] || conda deactivate || return $?
        conda activate "$name" || return $?
        echo "Activated conda environment $name"
    fi
}
function _vrun() {
    local envs=("${(@f)$(get_conda_envs | awk '{print $1 ":" $2}')}")
    envs+=("${(@f)$(fd -HI -tf --exact-depth 3 "^.*activate$" \
        | rg ".*/bin/activate" \
        | awk -F'/bin/activate' '{print $1 ":" $0}' 2>/dev/null)}")
    [[ -n $envs ]] && _describe "environment" envs
}
compdef _vrun vrun

function dac() {
    if [ -n "$CONDA_DEFAULT_ENV" ]; then
        conda deactivate
    else
        deactivate
    fi
}

