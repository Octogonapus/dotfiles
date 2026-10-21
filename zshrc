#zmodload zsh/zprof

# Put anything that outputs up here, above the p10k instant prompt to avoid a big warning message that it prints

# because I always forget to tear down my docker compose environments
print_docker_uptime() {
  if ! command -v docker > /dev/null
  then
    return
  fi

  local now=$(date +%s)
  local yellow='\033[1;33m'
  local reset='\033[0m'

  timeout 3 docker ps --format '{{.ID}} {{.Names}} {{.RunningFor}}' | while read -r id name running_for; do
    start_time=$(timeout 3 docker inspect -f '{{.State.StartedAt}}' "$id")
    start_timestamp=$(date -d "$start_time" +%s)
    uptime_seconds=$(( now - start_timestamp ))

    if (( uptime_seconds > 28800 )); then
      echo -e "${yellow}Docker container '$name' (ID: $id) has been up for more than 8 hours${reset}"
    fi
  done
}
print_docker_uptime

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="powerlevel10k/powerlevel10k"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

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
# ENABLE_CORRECTION="true"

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
plugins=(
  git
  colored-man-pages
  zsh-autosuggestions
  zsh-completions
  zsh-syntax-highlighting
  docker
)

# eksctl completions and others. must go before compinit!
fpath=($fpath ~/.zsh/completion)
export ASDF_DATA_DIR="$HOME/.asdf"
fpath=(${ASDF_DATA_DIR}/completions $fpath)

if command -v kubectl > /dev/null; then
  _kubectl_comp="${ZSH_CACHE_DIR:-$HOME/.oh-my-zsh/cache}/completions/_kubectl"
  if [[ ! -f "$_kubectl_comp" ]]; then
    mkdir -p "${_kubectl_comp:h}"
    kubectl completion zsh >|"$_kubectl_comp"
  fi
  fpath=("${_kubectl_comp:h}" $fpath)
  unset _kubectl_comp
fi

ulimit -c unlimited

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
alias k="kubectl"

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

if [ -d "$HOME/.local/bin" ] ; then
    export PATH="$HOME/.local/bin:$PATH"
fi

export PATH=$PATH:$HOME/bin/:$HOME/liquibase/:$HOME/go/bin/
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

export AVR_BIN_DIR=$HOME/avr8-gnu-toolchain-linux_x86_64/bin/

if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  # Prefer OS binaries; Homebrew pulls in its own curl, etc. as dependencies
  path=(${path:#/home/linuxbrew/.linuxbrew/*} /home/linuxbrew/.linuxbrew/bin /home/linuxbrew/.linuxbrew/sbin)
fi

complete -C aws_completer aws

aws_docker_login() {
  local ACCOUNT_ID="$1"
  local REGION="${2:-us-east-2}"
  if [[ -z "$ACCOUNT_ID" ]]; then
    echo "Usage: aws_docker_login <account ID> <region (optional)>"
    return
  fi
  aws --profile "AWSAdministratorAccess-$ACCOUNT_ID" ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com"
}

aws_assume_role() {
  local ROLE_ARN="$1"
  local SESSION_NAME="$2"
  local DURATION_SECONDS="${3:-3600}"
  if [[ -z "$ROLE_ARN" || -z "$SESSION_NAME" ]]; then
    echo "Usage: aws_assume_role <role ARN> <session name> [duration seconds]"
    return 1
  fi

  local CREDS AK SK ST EXP
  CREDS="$(aws sts assume-role \
    --role-arn "$ROLE_ARN" \
    --role-session-name "$SESSION_NAME" \
    --duration-seconds "$DURATION_SECONDS" \
    --query 'Credentials.[AccessKeyId,SecretAccessKey,SessionToken,Expiration]' \
    --output text)" || return $?

  read -r AK SK ST EXP <<< "$CREDS"
  if [[ -z "$AK" || -z "$SK" || -z "$ST" ]]; then
    echo "Failed to parse credentials from sts assume-role output"
    return 1
  fi

  export AWS_ACCESS_KEY_ID="$AK"
  export AWS_SECRET_ACCESS_KEY="$SK"
  export AWS_SESSION_TOKEN="$ST"
  export AWS_SECURITY_TOKEN="$ST"
  export AWS_ASSUMED_ROLE_ARN="$ROLE_ARN"
  export AWS_ASSUMED_ROLE_SESSION_NAME="$SESSION_NAME"
  export AWS_ASSUMED_ROLE_EXPIRATION="$EXP"

  echo "Assumed role; expires at $EXP"
}

aws_unset_role() {
  unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_SECURITY_TOKEN
  unset AWS_ASSUMED_ROLE_ARN AWS_ASSUMED_ROLE_SESSION_NAME AWS_ASSUMED_ROLE_EXPIRATION
}

# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
__conda_setup="$("$HOME/miniconda3/bin/conda" 'shell.zsh' 'hook' 2> /dev/null)"
if [ $? -eq 0 ]; then
    eval "$__conda_setup"
else
    if [ -f "$HOME/miniconda3/etc/profile.d/conda.sh" ]; then
        . "$HOME/miniconda3/etc/profile.d/conda.sh"
    else
        export PATH="$HOME/miniconda3/bin:$PATH"
    fi
fi
unset __conda_setup
# <<< conda initialize <<<

command -v eksctl >/dev/null && . <(eksctl completion zsh)
command -v woodpecker-cli >/dev/null && . <(woodpecker-cli completion zsh)

export PATH=$PATH:/usr/local/cuda-12.1/bin/
export LD_LIBRARY_PATH=$LD_LIBRARY_PATH:/usr/local/cuda-12.1/lib64/

[[ -f /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]] && source /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
export NIXPKGS_ALLOW_UNFREE=1

command -v direnv >/dev/null && eval "$(direnv hook zsh)"

export PATH="${KREW_ROOT:-$HOME/.krew}/bin:$PATH"

# all git stuff
alias grbc="git rebase --continue"
alias gmm="git merge $(git_main_branch)"
alias gmc="git merge --continue"
alias gfa="git fetch --all --prune --tags --jobs=10"

alias gbl="git blame -w -C -C -C" # ignore whitespace and be smart about moved lines in any commit. slow but helpful
gfom() {
	git fetch origin "$(git_main_branch):$(git_main_branch)"
}
gfum() {
	git fetch upstream "$(git_main_branch):$(git_main_branch)"
}
gpum() {
	git pull upstream "$(git_main_branch):$(git_main_branch)"
}
gmb() {
	git merge-base HEAD "$(git_main_branch)"
}
unalias gta
gta() {
	git tag -sa "$@"
}
gtam() {
	local tag="$1"
	shift
	git tag -sa "$tag" -m "$tag" "$@"
}
gppr() {
    local branch remote url

    branch="$(git branch --show-current)" || return 1
    if [[ -z "$branch" ]]; then
        echo "Error: HEAD is detached." >&2
        return 1
    fi

    remote="$(git config --get "branch.$branch.remote")"
    if [[ -z "$remote" ]]; then
        echo "Error: no remote configured for branch '$branch'." >&2
        return 1
    fi

    url="$(git remote get-url "$remote")" || {
        echo "Error: remote '$remote' does not exist." >&2
        return 1
    }

    echo "About to push:"
    echo "  Remote: $remote ($url)"
    echo "  Branch: $branch"
    echo "  Source: HEAD"
    echo "  Destination: $remote:$branch"
    echo "  Hooks: disabled (--no-verify)"
    echo

    read -r "answer?Continue? [y/N] "
    [[ "$answer" =~ ^[Yy]$ ]] || {
        echo "Push cancelled."
        return 1
    }

    git push --no-verify "$remote" "HEAD:$branch"
}

# git diff
alias gd="git diff"
alias gdc="git diff --cached"
alias gdh="git diff HEAD\^..HEAD"
alias gdim="git diff-image"
alias gdsm="git diff --submodule=diff"
gdm() {
	git diff "$(git_main_branch)"..HEAD "$@"
}
gdms() {
	git diff "$(git_main_branch)"..HEAD --stat "$@"
}
gdcm() {
	git diff "$1^..$1"
}

# git commit
alias gcan="git commit -v -a --no-edit --amend"
gfu() {
	git commit --fixup "$1"
}
gfua() {
	git commit -a --fixup "$1"
}
gfuh() {
	git commit -a --fixup HEAD
}

gfui() {
  local commit=$(git log --oneline -n 50 | fzf --height=40% --reverse --no-sort --preview 'git show --stat --color=always {1}')
  if [[ -n "$commit" ]]; then
    git commit -a --fixup "$(echo "$commit" | awk '{print $1}')"
  fi
}

grevi() {
  # Capture fzf only after it exits (don't pipe fzf into read via < <(...) — TTY deadlock).
  local selection
  selection=$(git log --oneline -n 50 | fzf --multi --height=40% --reverse --no-sort --preview 'git show --stat --color=always {1}')
  [[ -z "$selection" ]] && return 0

  local -aU hashes
  hashes=()
  local short
  # First column is the abbreviated SHA for each pick line (newline-separated from fzf).
  while IFS= read -r short || [[ -n "$short" ]]; do
    [[ -z "$short" ]] && continue
    short="${short//$'\r'/}"
    hashes+=("$short")
  done < <(print -r -- "$selection" | awk 'NF { print $1 }')

  # If everything landed on one line: space-separated hex SHAs only (no subjects). Otherwise git gets one bad "revision".
  if [[ ${#hashes[@]} -eq 1 && "$hashes[1]" == *[[:space:]]* ]]; then
    local cand="$hashes[1]" w all_hex=1
    for w in ${=cand}; do
      [[ "$w" =~ ^[0-9a-f]{7,40}$ ]] || all_hex=0
    done
    if [[ $all_hex -eq 1 ]]; then
      hashes=(${=cand})
    fi
  fi

  [[ ${#hashes[@]} -eq 0 ]] && return 0

  # Newest first; one full SHA per line (read — not ${(f)$( )}, which can leave one space-joined word).
  local -a sorted_full
  sorted_full=()
  local fullhash
  while IFS= read -r fullhash || [[ -n "$fullhash" ]]; do
    [[ -z "$fullhash" ]] && continue
    sorted_full+=("$fullhash")
  done < <(for x in "${hashes[@]}"; do git log -1 --format='%ct %H' "$x"; done | sort -rn | awk '{ print $NF }')

  local h
  for h in "${sorted_full[@]}"; do
    [[ -z "$h" ]] && continue
    git revert --no-edit "$h" || return 1
  done
}

# github cli
alias gpw="gh pr view --web"
alias grw="gh repo view -w"
alias gpc="gh pr create --assignee Octogonapus"
alias gpm="gh pr merge --squash --delete-branch"
alias gps="gh pr view --json title,number,state,url,mergeable,mergeStateStatus --jq '{title,number,state,url,mergeable,mergeStateStatus}'"
gprl() {
	echo "$(gh pr view --json url --jq .url)"
}

git_squash_branch() {
    if [ `git status --porcelain=1 | wc -l` -ne 0 ]; then
        echo "error: i won't squash if you have uncommitted changes!"
        return 1
    fi
    rev=$(git rev-parse HEAD)
    git reset $(git merge-base main $(git branch --show-current))
    echo "You were at: $rev"
}

unalias gb
gb() {
	if [ $# -eq 0 ]; then
		for k in $(git branch | sed 's/^..//')
		do
			echo -e $(git log --color=always -1 --pretty=format:"%Cgreen%ci %Cblue%cr%Creset" $k --)\\t"$k"
		done | sort
	else
		git branch "$@"
	fi
}
compdef _git gb=git-branch

gmo() {
	git merge "origin/$1"
}
compdef _git gmo=git-merge

export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PATH"
command -v pyenv >/dev/null && eval "$(pyenv init -)"

export PATH="$HOME/go/bin:$PATH"

[[ -f /opt/intel/oneapi/vtune/latest/env/vars.sh ]] && source /opt/intel/oneapi/vtune/latest/env/vars.sh

export PATH="$HOME/bin:$PATH"

alias dc="docker compose"
alias dcd="docker compose down"
alias dcl="docker compose logs -f -n 10"

kill_all_docker_containers() {
    ids=($(docker ps -q))
    for id in $ids; do
        docker kill "$id"
    done
}

# >>> juliaup initialize >>>

# !! Contents within this block are managed by juliaup !!

path=('/home/salmon/.juliaup/bin' $path)
export PATH
# Tab completion for juliaup and julia channel selection
[ -f "/home/salmon/.julia/juliaup/completions/zsh.zsh" ] && source "/home/salmon/.julia/juliaup/completions/zsh.zsh"

# <<< juliaup initialize <<<

julia_manifest() {
	local dir=$(pwd)
	while [[ "$dir" != '/' ]]; do
		if [[ -f "$dir/Manifest.toml" ]]; then
			JULIA_VER=$(grep julia_version "$dir/Manifest.toml" | cut -d'=' -f2 | xargs)
			echo "using: $dir/Manifest.toml"
			break
		fi
		dir=$(dirname "$dir")
	done
	julia +"$JULIA_VER" "$@"
}

ls_core_dumps() {
	local ROOT="/mnt/c/Users/salmon/AppData/Local/Temp/wsl-crashes/"
	find "$ROOT" -type f -printf '%s %t %p\n'
}

bump_pr() {
    local pr="$1"
    
    if [[ -z "$pr" ]]; then
        echo "Usage: nump_pr <github-pr-url>"
        return 1
    fi
    
    local repo=$(echo "$pr" | sed -E 's|(https://github.com/([^/]+/[^/]+))/pull/([0-9]+).*|\1.git|')
    local pr_number=$(echo "$pr" | sed -E 's|.*/pull/([0-9]+).*|\1|')
    local dir=$(mktemp -d)
    
    gh repo clone "$pr" "$dir" || return 1
    cd "$dir" || return 1
    
    gh pr checkout "$pr" || return 1
    
    git commit --allow-empty -m "chore: empty commit to trigger build" || return 1
    git push origin || return 1
    
    cd - || return 1
    rm -rf "$dir" || return 1
}

pull_all_git_repos_in_pwd() {
  setopt local_options null_glob

  max_jobs=3

  for dir in */; do
    [[ -d "$dir/.git" ]] || continue

    # throttle BEFORE starting a new job
    while (( $(jobs -p | wc -l) >= max_jobs )); do
      sleep 0.2
    done

    echo "----"
    echo "Updating $dir"

    (
      cd "$dir" || exit 1
      git pull --ff-only
    ) &
  done

  wait
}

# pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
# pnpm end

# Add RVM to PATH for scripting. Make sure this is the last PATH variable change.
export PATH="$PATH:$HOME/.rvm/bin"

utc() {
  echo "UTC:   $(date -u -d "@$1")"
  echo "Local: $(date -d "@$1")"
}

sutc() {
  echo "UTC:   $(date -u -d "@$1" +"%F %T")"
  echo "Local: $(date -d "@$1" +"%F %T")"
}

alias p="pnpm"
alias px="pnpx"
alias pxu="pnpx npm-check -u"
alias pb="pnpm run build"
alias pd="pnpm run dev"
alias pt="pnpm run tauri"
alias pi="pnpm install"
alias pa="pnpm audit"

tssh() {
  if [[ "$1" == *"internal.irrational.engineering"* ]]; then
    local yellow='\033[1;33m'
    local reset='\033[0m'
    echo -e "${yellow}Warning: you probably meant to use ssh not tssh${reset}"
    tailscale ssh "$@"
  fi
  tailscale ssh "$@"
}

# Tab-complete the hostname part of `tssh user@host` from `tailscale status`.
# zsh handles the rest natively: a single match is filled in, multiple matches
# get the longest common prefix filled in plus an interactive selection menu.
_tssh() {
  local name online expl
  local -a hosts colors
  while IFS=$'\t' read -r name online; do
    [[ -z "$name" ]] && continue
    hosts+=("$name")
    # offline hosts get bold-red coloring in the completion listing
    [[ "$online" != "true" ]] && colors+=("=${name}=01;31")
  done < <(tailscale status --json 2>/dev/null \
    | jq -r '(.Self, (.Peer[]?)) | select(.DNSName != null and .DNSName != "") | "\(.DNSName | split(".")[0])\t\(.Online)"' 2>/dev/null)
  (( ${#hosts} )) || return 1
  # list-colors is looked up per match tag, so the matches must carry a tag
  # (added via _wanted) for this command-scoped style to take effect.
  if (( ${#colors} )); then
    zstyle ':completion:*:*:tssh:*' list-colors "${colors[@]}"
  else
    zstyle -d ':completion:*:*:tssh:*' list-colors
  fi
  compset -P '*@'   # treat the user@ prefix as already typed, complete the host
  _wanted hosts expl host compadd -a hosts
}
compdef _tssh tssh
# match the typed text anywhere in the hostname, case-insensitively
zstyle ':completion:*:*:tssh:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'l:|=* r:|=*'
zstyle ':completion:*:*:tssh:*' menu select
tst() {
  if [[ -z "$1" ]]; then
    tailscale status
  else
    tailscale status | grep "$1"
  fi
}
alias tping="tailscale ping"

export RUST_BACKTRACE=1
[[ -S "$HOME/.1password/agent.sock" ]] && export SSH_AUTH_SOCK="$HOME/.1password/agent.sock"
export BROWSER="/mnt/c/Program Files/Google/Chrome/Application/chrome.exe"

export ASDF_DATA_DIR="$HOME/.asdf"
export PATH="$ASDF_DATA_DIR/shims:$PATH"
# asdf scripts must be sourced after setting PATH and after sourcing oh-my-zsh.sh
[[ -f "${ASDF_DATA_DIR}/plugins/golang/set-env.zsh" ]] && source "${ASDF_DATA_DIR}/plugins/golang/set-env.zsh"

unshare_net() {
	local dir cmd_string
	dir=$(pwd)
	cmd_string=$(printf '%q ' "$@")
	sudo unshare --net --fork su - "$USER" -c "cd $(printf '%q' "$dir") && $cmd_string"
}

export ANSIBLE_NOCOWS=1

alias ccf="cargo clippy --fix"

export FZF_DEFAULT_COMMAND='rg --hidden -l ""'

rec_sed() {
	[ "$#" -ne 3 ] && {
		echo "Usage: rec_sed <dir> <pattern> <replacement>" >&2
		return 1
	}
	find "$1" -type f -print0 | xargs -0 sed -i "s/$2/$3/g"
}

alias diga="dig -t ANY"

# platform-specific
[[ -f "$HOME/.zshrc_wsl" ]] && source "$HOME/.zshrc_wsl"

# zshrc_local must come last
if [[ -f "$HOME/.zshrc_local" ]]; then
  source "$HOME/.zshrc_local"
else
  echo "$HOME/.zshrc_local does not exist! You probably forgot to install it manually."
fi

[[ -f "$HOME/.safe-chain/scripts/init-posix.sh" ]] && source "$HOME/.safe-chain/scripts/init-posix.sh"

#zprof

# opencode
export PATH=/home/salmon/.opencode/bin:$PATH

# dcg: warn if hook was silently removed from Claude Code settings
if command -v dcg &>/dev/null && command -v jq &>/dev/null; then
  if [ -f "$HOME/.claude/settings.json" ] && \
     ! jq -e '.hooks.PreToolUse[]? | select(.hooks[]?.command | test("dcg$"))' \
       "$HOME/.claude/settings.json" &>/dev/null; then
    printf '\033[1;33m[dcg] Hook missing from ~/.claude/settings.json — run: dcg install\033[0m\n'
  fi
fi

# bun completions
[ -s "/home/salmon/.bun/_bun" ] && source "/home/salmon/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# stm32
[[ -f /etc/profile.d/cubeclt-bin-path_1.22.0.sh ]] && source /etc/profile.d/cubeclt-bin-path_1.22.0.sh

stlink-permit() {
    local usb_path

    usb_path=$(
        lsusb | awk '
            /ST-LINK|STLINK/ {
                gsub(":", "", $4)
                printf "/dev/bus/usb/%s/%03d\n", $2, $4
                exit
            }
        '
    )

    if [[ -z "$usb_path" ]]; then
        printf 'ST-Link device not found\n' >&2
        return 1
    fi

    sudo setfacl -m "u:$(id -un):rw" "$usb_path"
    printf 'Permitted %s\n' "$usb_path"
}

# dcg: warn if hook was silently removed from Claude Code settings
if command -v dcg &>/dev/null && command -v jq &>/dev/null; then
  if [ -f "$HOME/.claude/settings.json" ] && \
     ! jq -e '.hooks.PreToolUse[]? | select(.hooks[]?.command | test("dcg\"?$"))' \
       "$HOME/.claude/settings.json" &>/dev/null; then
    printf '\033[1;33m[dcg] Hook missing from ~/.claude/settings.json — run: dcg install\033[0m\n'
  fi
fi
