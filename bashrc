#shortcut variables
export VM=/media/fureasu/DATA/VirtualMachines
export docker=/media/fureasu/DATA/DevOps/YamlObjects/docker
export k8s=/media/fureasu/DATA/DevOps/YamlObjects/kubernetes
export Download=/media/fureasu/DATA/Download
export DevOps=/media/fureasu/DATA/DevOps
export DATA=/media/fureasu/DATA
export iac=$DevOps/iac
export Media=/media/fureasu/DATA/Media
export Programming=/media/fureasu/DATA/Programming
export OSImages=/media/fureasu/DATA/OSImages
export MMR=/media/fureasu/DATA/MMR
export sshu=/media/fureasu/DATA/DevOps/sshu

#prompt decoration section
# Colors
C0="\[\e[0m\]"    # reset
C1="\[\e[1;31m\]" # red
C2="\[\e[1;32m\]" # green
C3="\[\e[1;33m\]" # yellow
C4="\[\e[1;34m\]" # blue
C5="\[\e[1;35m\]" # violet
C6="\[\e[1;36m\]" # cyan
C7="\[\e[1;37m\]" # white/gray

# Capture last exit code before any prompt functions run
PROMPT_COMMAND='EXIT_CODE=$?'

# Color the prompt symbol green on success, red on failure
exit_color() {
    if [[ $EXIT_CODE -eq 0 ]]; then
        printf '\e[1;32m'
    else
        printf '\e[1;31m'
    fi
}

# Pure-Bash Fish-style path truncation (zero subshells)
short_pwd() {
    local p="${PWD/#$HOME/\~}"
    [[ "$p" == "/" || "$p" == "~" ]] && { echo "$p"; return; }

    local IFS='/'
    local parts=($p)
    local out=""
    local count=${#parts[@]}

    for ((i=0; i<count-1; i++)); do
        if [[ -z "${parts[i]}" ]]; then
            out+="/"
        elif [[ "${parts[i]}" == .* ]]; then
            out+="${parts[i]:0:2}/"
        else
            out+="${parts[i]:0:1}/"
        fi
    done
    echo "${out}${parts[count-1]}"
}

# Safe Git branch wrapper
git_status() {
    declare -F __git_ps1 >/dev/null && __git_ps1 " (%s)"
}

# Kubectl context (toggled via show-kctx / hide-kctx)
kubectl_context() {
    local output
    output=$(kubectl config current-context 2>/dev/null)
    [[ -z "$output" ]] && output="none"
    echo "⚓ $output"
}

# Recording status
recording_status() {
    [[ "$RECORDING" == "true" ]] && echo " 🎥"
}

# OpenVPN3 status (fast-paths via /sys/class/net before spawning binary)
ovpn_status() {
    # Skip expensive D-Bus/CLI query if no tun interface exists
    compgen -G "/sys/class/net/tun*" >/dev/null || return

    if command -v openvpn3 >/dev/null 2>&1; then
        local line config_name sessions=()
        while read -r line; do
            if [[ "$line" =~ "Config name:" ]]; then
                config_name="${line#*Config name: }"
                sessions+=("$config_name")
            fi
        done < <(openvpn3 sessions-list 2>/dev/null)

        if [[ ${#sessions[@]} -gt 0 ]]; then
            (IFS=,; echo " [${sessions[*]}]")
        fi
    fi
}

# Cloudflare WARP status (instant interface check)
warp_status() {
    [[ -d /sys/class/net/CloudflareWARP ]] && echo " [WARP]"
}

# Build default prompt
default_prompt="$C0[$C6🐧 \u@\h:$C4\$(short_pwd)$C0]$C5\$(git_status)$C3\$(ovpn_status)\$(warp_status)\$(recording_status)$C0\n\[\$(exit_color)\]\$$C0 "

export PS1="$default_prompt"
export PS2="-> "

# Toggle functions for Kubernetes context
show-kctx() {
    export PS1="$C4(\$(kubectl_context)) $default_prompt"
}

hide-kctx() {
    export PS1="$default_prompt"
}

#required system variables#
export GTK_THEME=WhiteSur-Dark
export BAT_THEME=ansi
export PATH=$HOME/.scripts:/media/fureasu/DATA/Programs/Godot:$HOME/.vsdbg:/usr/local/go/bin:/opt/flutter/bin:$HOME/.pulumi/bin:$PATH
export MANPAGER="vim +MANPAGER --not-a-term -"
export GOPATH="$DATA/gopath"
export GOCACHE="$DATA/.cache/go-build"

#alias#
alias godot='Godot_v4.4.1-stable_linux.x86_64'
alias k='kubectl'
alias setterm='export TERM=xterm-256color'
alias ssh='TERM=xterm-256color ssh'

#kubectl auto-complete#
if command -v kubectl >/dev/null 2>&1; then
    source <(kubectl completion bash)
    complete -o default -F __start_kubectl k
fi

# proxy
#export http_proxy="http://192.168.100.13:8080"
#export https_proxy="http://192.168.100.13:8080"
#export no_proxy="localhost,127.0.0.1,*.lab.local,*.k8s.local"

#kubectl use context
kuc() { source "$HOME/.local/bin/kuc.sh" "$@"; show-kctx; }
