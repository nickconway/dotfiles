alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'

alias -- -='cd -'
alias 1='cd -1'
alias 2='cd -2'
alias 3='cd -3'
alias 4='cd -4'
alias 5='cd -5'
alias 6='cd -6'
alias 7='cd -7'
alias 8='cd -8'
alias 9='cd -9'

alias a='ansible'
alias ah='ansible-doc --list | awk "{print \$1}" | fzf --preview "ansible-doc {1}" --preview-window=right:70% | xargs ansible-doc'
alias ap='ansible-playbook'
alias apl='ansible-playbook --limit localhost'
alias av='ansible-vault'

alias ai='mods'

function atuin-fix() {
    atuin store purge
    atuin store verify
    atuin store push --force
    atuin store pull --force
    atuin store rebuild history
    atuin sync
}

alias awsp='export AWS_PROFILE="$(grep "\[" ~/.aws/credentials | cut -c 2- | rev | cut -c 2- | rev | fzf)"'

alias nf='fastfetch'
alias pf='fastfetch'
alias ff='fastfetch'

alias atuin-login='atuin login -u "$ATUIN_USER" -p "$ATUIN_PASSWORD" -k "$ATUIN_KEY"'
alias atuin-rekey='atuin store rekey "$ATUIN_KEY"'

alias bat='bat --style=plain'

alias c='clear'
alias cat='bat --style=plain'
alias cata='bat --style=plain --show-all'
alias cds=$'cd "$(tmux display-message -p \'#{session_path}\')"'

command -v cmatrix &>/dev/null && CMATRIX_BIN=$(which cmatrix)
function cmatrix() {
    [[ -n $TMUX ]] && tmux set status off
    "${CMATRIX_BIN:-cmatrix}" -s "$@"
    [[ -n $TMUX ]] && tmux set status on
}

alias clipqr='wl-paste | qrencode -t utf8'

alias common='grep -xf'

alias desktop='s desktop'

alias dbr='eval "$(devbox global shellenv --recompute)"'

function dr() {
    if [[ $# -gt 0 ]]; then
        docker restart $@
    else
        local SELECTED=$(docker ps -a --format {{.Names}} | fzf --prompt=" > ")
        [[ -z $SELECTED ]] || docker restart $SELECTED
    fi
}

alias dc="docker compose"
alias dcb="docker compose build"
alias dcd="docker compose down"
alias dce="docker compose exec"
alias dck="docker compose kill"
alias dcl="docker compose logs"
alias dclf="docker compose logs -f"
alias dcps="docker compose ps"
alias dcpull="docker compose pull"
alias dcr="docker compose run"
alias dcrs="docker compose restart"
alias dcrm="docker compose rm"
alias dcstart="docker compose start"
alias dcstop="docker compose stop"
alias dcu="docker compose up -d --build"
alias dcub="docker compose up --build"
alias dcudb="docker compose up -d --build"
alias dcupdate="docker compose up -d --pull=always"

alias dnn='dotnet new'
alias dnr='dotnet run'
alias dnt='dotnet test'
alias dnw='dotnet watch'
alias dnwr='dotnet watch run'
alias dnwt='dotnet watch test'
alias dns='dotnet sln'
alias dna='dotnet add'
alias dnp='dotnet pack'
alias dng='dotnet nuget'
alias dnb='dotnet build'

alias er='systemctl --user restart pipewire pipewire-pulse && flatpak kill com.github.wwmm.easyeffects && flatpak run com.github.wwmm.easyeffects --gapplication-service &> /dev/null &!'

alias f='find-edit'

function fn() {
    local SELECTED="$(fzf --preview="bat --color=always --style=plain {}")"
    [[ -n "$SELECTED" ]] && echo "$SELECTED" | xargs -d '\n' $EDITOR
}

alias g='git status'
function ga() {
    if [[ $# -gt 0 ]]; then
        git add $@
    else
        git add "$(git rev-parse --show-toplevel)"
    fi
}
alias gaa='git add --all'
alias gb='git branch -vv'
alias gc='git commit -v'
alias gca='git commit -av'
alias gcai='git-commit-ai'
alias gcam='git commit -a -m'
alias gcamend='git commit --amend'
alias gcamendn='git commit --amend --no-edit'
alias gce='git commit -e'

function gcd() {
    GCD="$(date '+%m-%d-%Y %H:%M:%S' | gum input --header "Enter a date:")"
    GCD="${GCD:-$(date)}"
    GIT_COMMITER_DATE="$GCD" git commit --date "$GCD" -a
}

function gcf() {
    if [[ -n $1 ]]; then
        COMMIT_HASH=$1
    else
        COMMIT_HASH=$(glogv)
    fi

    if [[ -z $COMMIT_HASH ]]; then
        return
    fi

    git commit --fixup $COMMIT_HASH
    GIT_SEQUENCE_EDITOR=: git rebase -i "$COMMIT_HASH"~
}

alias gcm='git commit -m'

function gcl() {
    gh repo clone "$@" -- --recurse-submodules || gt repo clone "$@" -- --recurse-submodules || git clone --recurse-submodules "$@"
}

function gco() {
    if [[ $# -gt 0 ]]; then
        git checkout "$1"
    else
        HASH=$(_fzf_git_hashes)
        [[ -n "$HASH" ]] && git checkout "$HASH"
    fi
}

alias gcom='git checkout main && git pull origin main'
alias gcp='git cherry-pick'
alias gd='git diff'
alias gds='git diff --staged'

function gec() {
    COMMANDS=()

    while read -r F; do
        if [[ -e "$F" ]]; then
            LINE="$(git diff --unified=0 "$@" "$F" | grep -Po '^\+\+\+ ./\K.*|^@@ -[0-9]+(,[0-9]+)? \+\K[0-9]+(,[0-9]+)?(?= @@)' | xargs | awk '{print $2}')"

            ROW=$(echo $LINE | awk -F ',' '{print $1}')
            COORDS="${ROW}G^"

            COMMAND="execute \"e $F | normal $COORDS\""
            COMMAND="${COMMAND//\#/\\#}"
            COMMAND="${COMMAND//\%/\\\\%}"

            if [[ -n "${COMMANDS:-}" ]]; then
                COMMAND="| $COMMAND"
            fi

            COMMANDS+=("$COMMAND")
        fi
    done <<<"$({
        gd --name-only "$@"
        gd --staged --name-only "$@"
    })"

    "$EDITOR" -c "${COMMANDS[*]}" -c bfirst
}

function gecu() {
    {
        gd --name-only "$@"
        gd --staged --name-only "$@"
        git ls-files -o --exclude-standard "$@"
    } | xargs $EDITOR
}

function ggp() {
    if [[ -n $1 ]]; then
        git push origin HEAD:refs/for/$1
    else
        git push origin HEAD:refs/for/master
    fi
}

function gi() {
    if [[ $# -eq 0 ]]; then
        local GI_TYPE="$(curl -sfL https://www.toptal.com/developers/gitignore/api/list | tr "," "\n" |
            fzf --preview="curl -sfLw '\n' https://www.toptal.com/developers/gitignore/api/{} | bat -l 'Git Ignore' --color=always --style=plain")"
    else
        local GI_TYPE="$(echo $@ | sed "s/ /,/g")"
    fi
    [[ -n "$GI_TYPE" ]] && curl -sfLw '\n' https://www.toptal.com/developers/gitignore/api/"$GI_TYPE" |
        grep -v '# Created' | grep -v '# Edit at' | grep -v '# End of' |
        sed '1{/^$/d}' | sed '1{/^$/d}' |
        sed '${/^$/d}' | sed '${/^$/d}'

}

GIT_LOG_FORMAT='%Cred%h -%C(auto)%d%Creset %s %C(bold)%Cgreen(%cd) %Cblue(%an)%Creset'
alias gif='git update-index --assume-unchanged'
alias gl='git pull'
alias glr='git pull --recurse-submodules'
alias glog='git log --graph --pretty=format:$GIT_LOG_FORMAT --abbrev-commit --date=short'
alias glogv='_fzf_git_hashes'
alias gm='git merge'
alias gmm='git merge main'
alias gms='git merge --squash'
alias gp='git push'
alias gr='git reset'
alias grb='git rebase'
alias grba='git rebase --abort'
alias grbc='git rebase --continue'
alias grbi='git rebase -i'
alias grbiq='git -c sequence.editor=: rebase -i'
alias gre='git remote'
alias grh='git reset --hard'
alias greu='git remote update'
alias gs='git stash'
alias gsa='git stash --all'
alias gsu='git stash --include-untracked'

function gsp() {
    if ! git rev-parse --is-inside-work-tree &>/dev/null; then
        return
    fi

    if [[ -z "$@" ]]; then
        if [[ "$(git stash list | wc -l)" == "0" ]]; then
            return
        elif [[ "$(git stash list | wc -l)" == "1" ]]; then
            git stash pop
        else
            STASH=$(_fzf_git_stashes)
            [[ -n "$STASH" ]] && git stash pop $STASH
        fi
    else
        git stash pop $@
    fi
}

function gsw() {
    if [[ "$@" == "-" ]]; then
        git switch -
    elif [[ -z "$@" ]]; then
        BRANCH=$(_fzf_git_branches)
        [[ -n "$BRANCH" ]] && git switch "$(echo "$BRANCH" | cut -d '/' -f 2-)"
    else
        git switch $@ 2>/dev/null || git switch -c $@
    fi
}

alias gus='git submodule update --recursive --remote --init && git submodule status | grep -q "^+" && echo "Updated submodules" || echo "No updates available"'

function gwt() {
    WORKTREE="$(_fzf_git_worktrees)"
    [[ -n "$WORKTREE" ]] && cd "$WORKTREE"
}

function gwta() {
    if [[ -z "${2:-}" ]]; then
        REF="$(git remote show origin | sed -n '/HEAD branch/s/.*: //p')"
    elif [[ "${2:-}" == "-s" ]]; then
        REF="$(_fzf_git_all_refs)"
    else
        REF="$2"
    fi
    BRANCH="$(echo "$REF" | cut -d '/' -f 2-)"
    SUFFIX="$(echo "${1:-${BRANCH}}" | tr '/' '-')"
    WORKTREE_PATH="$(git worktree list | awk 'NR==1{print $1}')"+"$SUFFIX"
    [[ -n "$REF" ]] && git worktree add -b "$SUFFIX" "$WORKTREE_PATH" "$REF" && cd "$WORKTREE_PATH"
}

function grl() {
    git reflog --format='%Cred%h - %C(blue)%gd%C(auto)%d %Creset%gs' --color | fzf --min-height=20 --border --tmux center,80% --preview-window='right,50%,border-left' --reverse --ansi --border-label ' Reflogs ' --preview "git show --color=always {3} | delta" "$@" |
        awk '{print $3}'
}

function ghc() {
    mkdir -p $PROJECT_DIR
    (
        cd $PROJECT_DIR
        GH_FORCE_TTY=100% gh repo list | tail -n +5 | fzf --tmux center,80% --ansi --preview 'GH_FORCE_TTY=100% gh repo view {1}' --border-label " Clone GitHub Repo " --preview-window down | awk '{print $1}' | xargs gh repo clone
    )
}

function ghpr() {
    if ! git rev-parse --is-inside-work-tree &>/dev/null; then
        echo "Not inside a git repository"
        return
    fi
    GH_FORCE_TTY=100% gh pr list -L 1000 | tail -n +5 | fzf --tmux center,80% --ansi --preview 'GH_FORCE_TTY=100% gh pr view {1}' --border-label " Checkout PR " --preview-window down | awk '{print $1}' | xargs gh pr checkout
}

function ghprm() {
    GH_FORCE_TTY=100% gh pr list -L 1000 | tail -n +5 | fzf --tmux center,80% --ansi --preview 'GH_FORCE_TTY=100% gh pr view {1}' --border-label " Merge PR " --preview-window down | awk '{print $1}' | xargs gh pr checkout
    gsw -
    gm -
}

function gpge() {
    gpg --export --armor "$@" >~/.config/gpg/"$@".pub.asc
    gpg --export-secret-keys --armor "$@" >~/.config/gpg/"$@".priv.asc
    gpg --export-secret-subkeys --armor "$@" >~/.config/gpg/"$@".sub-priv.asc
    gpg --export-ownertrust >~/.config/gpg/"$@".trust
}

alias internet-connection='ping -c 1 8.8.8.8 &> /dev/null'

alias j='just'
alias jc='just --choose'

alias k='kubectl'

alias ka='_ka(){ kubectl "$@" --all-namespaces;  unset -f _ka; }; _ka'
alias kaf='kubectl apply -f'

alias ke='kubectl exec -it'

alias kcuc='kubectl config use-context'
alias kcsc='kubectl config set-context'
alias kcdc='kubectl config delete-context'
alias kccc='kubectl config current-context'

# List all contexts
alias kcgc='kubectl config get-contexts'

# General aliases
alias kdel='kubectl delete'
alias kdelf='kubectl delete -f'

# Pod management.
alias kgp='kubectl get pods'
alias kgpl='kgp -l'
alias kgpn='kgp -n'
alias kgpsl='kubectl get pods --show-labels'
alias kgpa='kubectl get pods --all-namespaces'
alias kgpw='kgp --watch'
alias kgpwide='kgp -o wide'
alias kep='kubectl edit pods'
alias kdp='kubectl describe pods'
alias kdelp='kubectl delete pods'
alias kgpall='kubectl get pods --all-namespaces -o wide'

# Service management.
alias kgs='kubectl get svc'
alias kgsa='kubectl get svc --all-namespaces'
alias kgsw='kgs --watch'
alias kgswide='kgs -o wide'
alias kes='kubectl edit svc'
alias kds='kubectl describe svc'
alias kdels='kubectl delete svc'

# Ingress management
alias kgi='kubectl get ingress'
alias kgia='kubectl get ingress --all-namespaces'
alias kei='kubectl edit ingress'
alias kdi='kubectl describe ingress'
alias kdeli='kubectl delete ingress'

# Namespace management
alias kgns='kubectl get namespaces'
alias kens='kubectl edit namespace'
alias kdns='kubectl describe namespace'
alias kdelns='kubectl delete namespace'
alias kcn='kubectl config set-context --current --namespace'

# ConfigMap management
alias kgcm='kubectl get configmaps'
alias kgcma='kubectl get configmaps --all-namespaces'
alias kecm='kubectl edit configmap'
alias kdcm='kubectl describe configmap'
alias kdelcm='kubectl delete configmap'

# Secret management
alias kgsec='kubectl get secret'
alias kgseca='kubectl get secret --all-namespaces'
alias kdsec='kubectl describe secret'
alias kdelsec='kubectl delete secret'

# Deployment management.
alias kgd='kubectl get deployment'
alias kgda='kubectl get deployment --all-namespaces'
alias kgdw='kgd --watch'
alias kgdwide='kgd -o wide'
alias ked='kubectl edit deployment'
alias kdd='kubectl describe deployment'
alias kdeld='kubectl delete deployment'
alias ksd='kubectl scale deployment'
alias krsd='kubectl rollout status deployment'

function kres() {
    kubectl set env $@ REFRESHED_AT=$(date +%Y%m%d%H%M%S)
}

# Rollout management.
alias kgrs='kubectl get replicaset'
alias kdrs='kubectl describe replicaset'
alias kers='kubectl edit replicaset'
alias krh='kubectl rollout history'
alias kru='kubectl rollout undo'

# Statefulset management.
alias kgss='kubectl get statefulset'
alias kgssa='kubectl get statefulset --all-namespaces'
alias kgssw='kgss --watch'
alias kgsswide='kgss -o wide'
alias kess='kubectl edit statefulset'
alias kdss='kubectl describe statefulset'
alias kdelss='kubectl delete statefulset'
alias ksss='kubectl scale statefulset'
alias krsss='kubectl rollout status statefulset'

# Port forwarding
alias kpf="kubectl port-forward"

# Tools for accessing all information
alias kga='kubectl get all'
alias kgaa='kubectl get all --all-namespaces'

# Logs
alias kl='kubectl logs'
alias kl1h='kubectl logs --since 1h'
alias kl1m='kubectl logs --since 1m'
alias kl1s='kubectl logs --since 1s'
alias klf='kubectl logs -f'
alias klf1h='kubectl logs --since 1h -f'
alias klf1m='kubectl logs --since 1m -f'
alias klf1s='kubectl logs --since 1s -f'

# File copy
alias kcp='kubectl cp'

# Node Management
alias kgno='kubectl get nodes'
alias kgnosl='kubectl get nodes --show-labels'
alias keno='kubectl edit node'
alias kdno='kubectl describe node'
alias kdelno='kubectl delete node'

# PVC management.
alias kgpvc='kubectl get pvc'
alias kgpvca='kubectl get pvc --all-namespaces'
alias kgpvcw='kgpvc --watch'
alias kepvc='kubectl edit pvc'
alias kdpvc='kubectl describe pvc'
alias kdelpvc='kubectl delete pvc'

# Service account management.
alias kdsa="kubectl describe sa"
alias kdelsa="kubectl delete sa"

# DaemonSet management.
alias kgds='kubectl get daemonset'
alias kgdsa='kubectl get daemonset --all-namespaces'
alias kgdsw='kgds --watch'
alias keds='kubectl edit daemonset'
alias kdds='kubectl describe daemonset'
alias kdelds='kubectl delete daemonset'

# CronJob management.
alias kgcj='kubectl get cronjob'
alias kecj='kubectl edit cronjob'
alias kdcj='kubectl describe cronjob'
alias kdelcj='kubectl delete cronjob'

# Job management.
alias kgj='kubectl get job'
alias kej='kubectl edit job'
alias kdj='kubectl describe job'
alias kdelj='kubectl delete job'

alias kctx='kubectl config use-context'
alias kns='kubectl config set-context --current --namespace'

alias l='ls'
alias la='ls -A'
alias ll='ls -lg'
alias lla='ls -lAg'
alias tree='ls --tree'

alias ls="$(command -v eza &>/dev/null && echo eza --icons auto --color auto || echo ls -h --color)"

alias lzd='[[ -n $TMUX ]] && tmux display-popup -w 90% -h 80% -B -E "cd \"$(pwd)\" && lazydocker" || lazydocker'

function lg() {
    if git rev-parse --is-inside-work-tree &>/dev/null; then
        [[ -n $TMUX ]] && tmux display-popup -w 90% -h 80% -B -E -d "$PWD" "lazygit $@" || lazygit $@
    else
        (
            cd ~
            [[ -n $TMUX ]] && tmux display-popup -w 90% -h 80% -B -E yadm enter lazygit $@ || yadm enter lazygit $@
        )
    fi
}

nvm_triggers=(nvm node npm npx pnpm yarn)

function lazynvm() {
    unset -f "${nvm_triggers[@]}"
    [ -s "$NVM_DIR/nvm.sh" ] && . $NVM_DIR/nvm.sh
}

for cmd in "${nvm_triggers[@]}"; do
    eval "function $cmd() {
        lazynvm
        npm \"\$@\"
    }"
done

alias monitor-mic='pactl list | grep -q module-loopback && pactl unload-module module-loopback || pactl load-module module-loopback source=@DEFAULT_SINK@'
alias mods='mods --theme base16'
alias md='mkdir -p'
alias mkdir='mkdir -p'
function mkcd() {
    mkdir -p -- "$1" && cd "$1"
}

alias n="$EDITOR"

alias notes='(mkdir -p "$NOTES_DIR" && cd "$NOTES_DIR" && $EDITOR)'

function np() {
    curl -d "$@" https://notifications.$SERVICES_BASE_DOMAIN/notifications -H "Authorization: Bearer ${NTFY_TOKEN}" &>/dev/null
}

function npa() {
    ARGS="$@"
    eval $@
    if [[ $? -eq 0 ]]; then
        curl -d "$ARGS finished successfully" https://notifications.$SERVICES_BASE_DOMAIN/notifications -H "Authorization: Bearer ${NTFY_TOKEN}" &>/dev/null
        command -v notify-send &>/dev/null && notify-send Command "$ARGS finished successfully"
    else
        curl -d "$ARGS failed" https://notifications.$SERVICES_BASE_DOMAIN/notifications -H "Authorization: Bearer ${NTFY_TOKEN}" &>/dev/null
        command -v notify-send &>/dev/null && notify-send Command "$ARGS failed"
    fi
}

alias pls='sudo $(fc -ln -1)'

alias r='rip'
function reload() {
    exec "$SHELL_NAME"
}

function repos() {
    (
        set -euo pipefail
        cd "$PROJECT_DIR" || return
        gh repo list --json name -q ".[].name" --limit 1000 | run '[[ -e $D ]] || gh repo '$*' $D'
        gt repo list --json full_name -q ".[].full_name" --limit 1000 | run '[[ -e $(basename $D) ]] || gt repo '$*' $D'
    )
}

function remove-whitespace() {
    rg '\s+$' -l ${1:-.} | xargs sed -i 's/\s\+$//g'
}

alias s='immersive-ssh'
alias server='s server'

alias steamdeck='s steamdeck'

function sci() {
    if [[ -e ~/.ssh/id_ed25519 ]]; then
        PUB_KEY="$(cat ~/.ssh/id_ed25519.pub)"
        ssh $@ "grep \"$PUB_KEY\" ~/.ssh/authorized_keys -q || echo \"$PUB_KEY\" >> ~/.ssh/authorized_keys"
    fi
}

function tldr() {
    if [[ $# -eq 0 ]]; then
        ~/.cargo/bin/tldr --list | fzf --preview 'tldr {1} --color=always' --preview-window=right:70% | xargs ~/.cargo/bin/tldr --color=always
        return
    fi
    ~/.cargo/bin/tldr $@
}

function toggleproxy() {
    test -z $http_proxy && {
        echo "Enabling proxy ✅"
        for i in http_proxy https_proxy HTTP_PROXY HTTPS_PROXY; do
            export $i=$PROXY
        done
    } || {
        echo "Disabling proxy ❌"
        unset http{,s}_proxy HTTP{,S}_PROXY
    }
}

command -v direnv &>/dev/null && alias tmux='direnv exec / tmux'
alias ta='tmux attach -t'
alias tad='tmux attach -d -t'
alias td='tmux detach'
alias tls='tmux list-sessions'
alias tksv='tmux kill-server'
alias tkss='tmux kill-session -t'
alias tmuxconf='$EDITOR ~/.config/tmux/tmux.conf'
alias ts='tmux-scratch'

function t() {
    tmux-sessionizer ${1:-${PWD}}
}

alias tt='tmux switch-client -l'
alias ttc='tmux switch-client -l && clear'

function tl() {
    if [[ $# -gt 0 ]]; then
        SELECTED="$1"
    else
        SELECTED=$(tmuxp ls | fzf --preview "bat --color=always --style=plain ~/.config/tmuxp/{}.yaml")
    fi
    test -n "$SELECTED" && TMUXP_START_DIR="$PWD" TMUXP_SESSION_NAME=$(basename "$PWD" | tr . _) tmuxp load "$SELECTED" -y >/dev/null
}

function tu() {
    if [[ $KERNEL == *"WSL"* ]]; then
        TS_COMMAND="tailscale.exe"
        TS_FLAGS="up --unattended --accept-routes=true --authkey $VPN_KEY"
    else
        TS_COMMAND="tailscale"
        TS_FLAGS="up --ssh --accept-routes=true --operator=$(whoami) --authkey $VPN_KEY"
    fi

    if command -v steamos-update 2>/dev/null; then
        TS_FLAGS+=" --advertise-tags=tag:client,tag:server"
    elif [[ $(yadm config --get-all local.class) == *"work"* ]]; then
        TS_FLAGS+=" --advertise-tags=tag:work"
    elif [[ $(yadm config --get-all local.class) == *"server"* ]]; then
        TS_FLAGS+=" --advertise-tags=tag:server"
    else
        TS_FLAGS+=" --advertise-tags=tag:client"
    fi

    if [[ $(yadm config --get-all local.class) == *"dns"* ]]; then
        TS_FLAGS+=" --accept-dns=false"
    fi

    echo "$TS_COMMAND $TS_FLAGS $*"
    eval "$TS_COMMAND $TS_FLAGS $*"

    echo "$TS_COMMAND set --auto-update"
    eval "$TS_COMMAND set --auto-update"
}

function tmux-set-env() {
    eval "tmux setenv -g $* \$$*"
}

alias talos-batch="kubectl get nodes -o wide | grep ' Ready' | awk '{print \$6}' | grep -v 'INTERNAL-IP' | xargs | sed 's/ /,/g' | xargs -I % talosctl -n %"

alias v='$EDITOR'

function venv() {
    if [[ ! -e .venv ]]; then
        uv venv "$@"
    fi
    source .venv/bin/activate
}

alias vm='s alma'

alias work='s work'

function x() {
    if command -v termux-reload-settings >/dev/null; then
        exit 0
    elif [[ -z $TMUX ]] || [[ -n "$TMUX_AUTO_SESSION" ]]; then
        exit 0
    else
        if [[ $(tmux list-panes | wc -l) -gt 1 || $(tmux list-windows | wc -l) -gt 1 ]]; then
            exit 0
        else
            tmux detach
        fi
    fi
}

alias xc='tmux detach && clear'
alias xd='tmux detach -E false'
alias xx='tmux switch-client -l && tmux kill-session'

eval "$(declare -f | sed -n '/^g.*\(\) {/ , /^}$/p' | sed 's/^g/y/' | sed 's/) {$/) {\n(cd $(yadm user-config -d)/g' | sed 's/^}$/)\n}/g')"

alias | sed 's/^alias //' | grep "^.*=.*git.*" | while read -r A; do
    l="$(cut -d = -f 1 <<<"${A/g/y}")"
    r="$(cut -d = -f 2- <<<"$A" | xargs)"

    which $l &>/dev/null || eval "function $l() { (cd \$(yadm user-config -d) && $r \$@) }"
    unset l
    unset r
done

function ya() {
    yadm add ${*:-\-u}
}

alias y="yadm status"
alias yalt="yadm alt"
alias yb='yadm bootstrap'
alias ycl="yadm config --get-all local.class"
alias ycla="yadm config --add local.class"
alias yclu="yadm config --unset-all local.class"
alias ydec="yadm decrypt"
alias yenc="yadm encrypt"
alias yls=$'yadm ls-files -s | grep -v \'^16\' | awk \'{print $4}\''

function yec() {
    (
        export GIT_DIR="$(yadm user-config -d)"
        export GIT_WORK_TREE="$HOME"

        cd
        COMMANDS=()

        while read -r F; do
            if [[ -e "$F" ]]; then
                LINE="$(yadm diff --unified=0 "$@" "$F" | grep -Po '^\+\+\+ ./\K.*|^@@ -[0-9]+(,[0-9]+)? \+\K[0-9]+(,[0-9]+)?(?= @@)' | xargs | awk '{print $2}')"

                ROW=$(echo $LINE | awk -F ',' '{print $1}')
                COORDS="${ROW}G^"

                COMMAND="execute \"e $F | normal $COORDS\""
                COMMAND="${COMMAND//\#/\\#}"
                COMMAND="${COMMAND//\%/\\\\%}"

                if [[ -n "${COMMANDS:-}" ]]; then
                    COMMAND="| $COMMAND"
                fi

                COMMANDS+=("$COMMAND")
            fi
        done <<<"$({
            yadm diff --name-only "$@"
            yadm diff --staged --name-only "$@"
        })"

        "$EDITOR" -c "${COMMANDS[*]}" -c bfirst
    )
}

function yl() {
    OLD_HASH="$(yadm rev-parse HEAD)"
    yadm pull
    NEW_HASH="$(yadm rev-parse HEAD)"

    [[ "$OLD_HASH" == "$NEW_HASH" ]] && return

    if yadm diff "$NEW_HASH" "$OLD_HASH" --name-only | grep -q .local/share/yadm/archive; then
        yadm decrypt
    fi

    if yadm diff "$NEW_HASH" "$OLD_HASH" --name-only | grep -q '##'; then
        yadm alt
    fi

    if yadm diff "$NEW_HASH" "$OLD_HASH" --name-only | grep -q '%%template'; then
        yadm list -a -d -e | grep '%%template' | make-templates
    fi

    if yadm diff "$NEW_HASH" "$OLD_HASH" --name-only | grep -q .config/shell; then
        exec $SHELL_NAME
    fi
}

function yp() {
    if [[ $# -eq 0 ]]; then
        yadm add -u
        yadm commit -v
    else
        yadm commit -v -a -m "$@"
    fi

    if [[ "$(yadm status -sb)" == *"ahead"* ]]; then
        yadm push
    fi
}

alias yu="yadm upgrade"
alias yuc="yadm user-config"

function yy() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(cat "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        cd "$cwd"
    fi
    rm -f "$tmp"
}

alias winget='winget.exe'
alias wsls='wsl.exe --shutdown'

alias z="zellij"

function dis() {
    "$@" &>/dev/null &
    disown
}

alias pacupg='sudo pacman -Syu'
alias pacin='sudo pacman -S'
alias paclean='sudo pacman -Sc'
alias pacins='sudo pacman -U'
alias paclr='sudo pacman -Scc'
alias pacre='sudo pacman -R'
alias pacrem='sudo pacman -Rns'
alias pacrep='pacman -Si'
alias pacreps='pacman -Ss'
alias pacloc='pacman -Qi'
alias paclocs='pacman -Qs'
alias pacinsd='sudo pacman -S --asdeps'
alias pacmir='sudo pacman -Syy'
alias paclsorphans='sudo pacman -Qdt'
alias pacrmorphans='sudo pacman -Rs $(pacman -Qtdq)'
alias pacfileupg='sudo pacman -Fy'
alias pacfiles='pacman -F'
alias pacls='pacman -Ql'
alias pacown='pacman -Qo'
alias pacupd="sudo pacman -Sy"

function paclist() {
    pacman -Qqe | xargs -I{} -P0 --no-run-if-empty pacman -Qs --color=auto "^{}\$"
}

function pacdisowned() {
    local tmp_dir db fs
    tmp_dir=$(mktemp --directory)
    db=$tmp_dir/db
    fs=$tmp_dir/fs

    trap "rm -rf $tmp_dir" EXIT

    pacman -Qlq | sort -u >"$db"

    find /etc /usr ! -name lost+found \
        \( -type d -printf '%p/\n' -o -print \) | sort >"$fs"

    comm -23 "$fs" "$db"

    rm -rf $tmp_dir
}

alias pacmanallkeys='sudo pacman-key --refresh-keys'

function pacmansignkeys() {
    local key
    for key in $@; do
        sudo pacman-key --recv-keys $key
        sudo pacman-key --lsign-key $key
        printf 'trust\n3\n' | sudo gpg --homedir /etc/pacman.d/gnupg \
            --no-permission-warning --command-fd 0 --edit-key $key
    done
}

if command -v xdg-open &>/dev/null; then
    function pacweb() {
        if [[ $# = 0 || "$1" =~ '--help|-h' ]]; then
            local underline_color="\e[${color[underline]}m"
            echo "$0 - open the website of an ArchLinux package"
            echo
            echo "Usage:"
            echo "    $bold_color$0$reset_color ${underline_color}target${reset_color}"
            return 1
        fi

        local pkg="$1"
        local infos="$(LANG=C pacman -Si "$pkg")"
        if [[ -z "$infos" ]]; then
            return
        fi
        local repo="$(grep -m 1 '^Repo' <<<"$infos" | grep -oP '[^ ]+$')"
        local arch="$(grep -m 1 '^Arch' <<<"$infos" | grep -oP '[^ ]+$')"
        xdg-open "https://www.archlinux.org/packages/$repo/$arch/$pkg/" &>/dev/null
    }
fi

alias yaconf='yay -Pg'
alias yaclean='yay -Sc'
alias yaclr='yay -Scc'
alias yaupg='yay -Syu'
alias yasu='yay -Syu --noconfirm'
alias yain='yay -S'
alias yains='yay -U'
alias yare='yay -R'
alias yarem='yay -Rns'
alias yarep='yay -Si'
alias yareps='yay -Ss'
alias yaloc='yay -Qi'
alias yalocs='yay -Qs'
alias yalst='yay -Qe'
alias yaorph='yay -Qtd'
alias yainsd='yay -S --asdeps'
alias yamir='yay -Syy'
alias yaupd="yay -Sy"

alias shell-debug='time DEBUGRC=1 '$SHELL_NAME' -i -c exit'

alias si='systemd-inhibit'
