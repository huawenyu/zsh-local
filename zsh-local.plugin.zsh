#!/usr/bin/env zsh
# vim: ft=zsh
# vim: set copyindent preserveindent et sts=0 sw=4 ts=4 :
#
# fix issue:
#    "perl: warning: Please check that your locale settings:"
#
# Global {{{1
# locale {{{2
me="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

# Check docker
if [ -f /.dockerenv ] || grep -Eq '(docker|containerd)' /proc/1/cgroup 2>/dev/null; then
    var_InDocker=1
else
    var_InDocker=0
fi

# my dev-var
export conf_fort=true
# Also should set ftpsvr/sftpsvr in /etc/hosts
export conf_use_sftp=true
[[ -n "$MYPATH_HEYTMUX" ]] || { export MYPATH_HEYTMUX="$HOME/script/heytmux"; }
[[ -n "$MYPATH_WORKREF" ]] || { export MYPATH_WORKREF="$HOME/workref"; }
[[ -n "$MYPATH_WORK" ]]    || { export MYPATH_WORK="$HOME/work"; }
[[ -n "$MYPATH_WIKI" ]]    || { export MYPATH_WIKI="$HOME/work-doc"; }

# The last path has highest priority, inserted in the front
the_insert_paths=( \
	"/snap/bin" \
	"/bin" \
	"/usr/bin" \
	"/usr/sbin" \
	"/usr/local/bin" \
	"/usr/local/sbin" \
	"/usr/.local/bin" \
	"$HOME/.cargo/bin" \
	"$HOME/perl5/bin" \
	"$HOME/.linuxbrew/bin" \
	"$HOME/.linuxbrew/sbin" \
	"/home/linuxbrew/.linuxbrew/bin" \
	"/home/linuxbrew/.linuxbrew/sbin" \
	"$HOME/.local/bin" \
	"$HOME/go/bin" \
	"$HOME/bin" \
	"/opt/ActiveTcl-8.6/bin" \
	"$HOME/script/python" \
	"$HOME/script" \
	"$HOME/generator" \
	"$HOME/dotwiki/tool" \
	"$MYPATH_WORKREF/fortiproxyautotest/autolib/dev" \
)

# The first path has higher-priority, but the whole has low-priority then existed PATH
the_append_paths=( \
	"$GOPATH/bin" \
	"/usr/lib64/qt-3.3/bin" \
	"/usr/lib64/ccache" \
)

# Don't do this, will make tmux C-x=clear-screen not work.
# - can't resolve the urxvt/window-terminal C-L make the screen blinking,
# - alacritty/gnome-terminal/xfce-terminal have no such issue
## Check keybinding:  bindkey
## https://unix.stackexchange.com/questions/285208/how-to-remove-a-zsh-keybinding-if-i-dont-know-what-it-does
## default Ctrl-L clear-screen, which cause the terminal blinking when tmux bindto select-left-pane
## bindkey -r "^L"

# Plugin define functions and zsh-completion
# avoid duplicate append
if [[ $PMSPEC != *f* ]]; then
    tmp=( "${0:h}/functions" )
    case ":$FPATH:" in
      *:"$tmp":*)
        ;;
      *)
        fpath+=$tmp
    esac
fi

# auto load all functions
autoload -Uz "${0:h}/functions"/*(.:t)
autoload -Uz compinit; compinit

# avoid duplicate append
if [[ $PMSPEC != *b* ]]; then
    tmp=( "${0:h}/bingit" )
    case ":$PATH:" in
      *:"$tmp":*)
        ;;
      *)
        path+=$tmp
    esac
fi

export LANG=en_US.UTF-8
export LANGUAGE=en_US.UTF-8
export LC_TYPE=en_US.UTF-8
export LC_CTYPE=en_US.UTF-8
export LC_ALL=en_US.UTF-8
# By default 0.4 second delay after hit the <ESC>
export KEYTIMEOUT=0

# basic {{{2
# If  set,  the shell does not follow symbolic links when executing commands
#   such as cd that change the current working directory
set -P

SAVEHIST=10000 # Number of entries
HISTSIZE=10000
HISTFILE=${HISTFILE:-$HOME/.zsh_history}
HISTCONTROL=erasedups
HISTIGNORE="?:??:???:&:ls:[bf]g:exit:pwd:free*:ls*:man*:clear:[ \t]*:hisotry*"
setopt append_history       # Don't erase history
setopt extended_history     # Add additional data to history like timestamp
setopt inc_append_history   # Add immediately
unsetopt hist_find_no_dups    # Don't show duplicates in search
setopt hist_ignore_space    # Don't into history if have space pre-command.
setopt histignorespace
setopt no_hist_beep         # Don't beep
setopt share_history        # Share history between session/terminals

# color {{{2
#   Black        0;30     Dark Gray     1;30
#   Red          0;31     Light Red     1;31
#   Green        0;32     Light Green   1;32
#   Brown/Orange 0;33     Yellow        1;33
#   Blue         0;34     Light Blue    1;34
#   Purple       0;35     Light Purple  1;35
#   Cyan         0;36     Light Cyan    1;36
#   Light Gray   0;37     White         1;37
#And then use them like this in your script:
#
#    .---------- constant part!
#    vvvv vvvv-- the code from above
RED='\033[0;31m'
NC='\033[0m' # No Color

apath="$HOME/dotwiki/lib/python" && \
    [ -d "$apath" ]  && [[ ":$PYTHONPATH:" != *":$apath:"* ]] && \
    { export PYTHONPATH=".:$apath:$PYTHONPATH"; }
apath="$HOME/script/awk/awk-libs" && \
    [ -d "$apath" ]  && [[ ":$AWKPATH:" != *":$apath:"* ]] && \
    { export AWKPATH=".:$apath:$AWKPATH"; }
apath="$HOME/script/awk" && \
    [ -d "$apath" ]  && [[ ":$AWKPATH:" != *":$apath:"* ]] && \
    { export AWKPATH=".:$apath:$AWKPATH"; }
apath="$HOME/go" && \
    [ -d "$apath" ]  && [[ ":$GOPATH:" != *":$apath:"* ]] && \
    { export GOPATH="$apath:$GOPATH"; }
apath="/usr/lib/jvm/java-8-oracle" && \
    [ -d "$apath" ]  && [[ ":$JAVA_HOME:" != *":$apath:"* ]] && \
    { export JAVA_HOME=".:$apath:$JAVA_HOME"; }
apath="/usr/java/latest" && \
    [ -d "$apath" ]  && [[ ":$JAVA_HOME:" != *":$apath:"* ]] && \
    { export JAVA_HOME=".:$apath:$JAVA_HOME"; }

## debug neovim python plugin:
#export NVIM_PYTHON_LOG_FILE=/tmp/log
#export NVIM_PYTHON_LOG_LEVEL=DEBUG
apath="$HOME/dotwiki/script/pretty-print" && \
    [ -d "$apath" ]  && [[ ":$JAVA_HOME:" != *":$apath:"* ]] && \
    { export GDB_PRETTY_PRINT=".:$apath:$GDB_PRETTY_PRINT"; }

# minicom line wrap: sudo -E minicom
export MINICOM="-w"
export RIPGREP_CONFIG_PATH=~/.ripgreprc
export SSLKEYLOGFILE=~/sslkey.log

#export JEMALLOC_PATH=$HOME/project/jemalloc
#export MALLOC_CONF="prof:true,prof_prefix:jeprof.out"

# batcat: sudo apt install bat
export BAT_THEME="Monokai Extended"

# basic helper functions {{{2
#
# https://mrigank11.github.io/2018/03/zsh-auto-completion/

# Comtomize config {{{1
## Loading path {{{2}}}
for a_path in "${the_insert_paths[@]}"; do
	[ -d $a_path ] && {  insertpath $a_path;  }
done

for a_path in "${the_append_paths[@]}"; do
	[ -d $a_path ] && {  appendpath $a_path;  }
done

path-chk-dup
export PATH=${PATH}

## Loading customize local bashrc {{{2}}}
if [ -f "$HOME/.local/local" ]; then
    #echo "load local succ!"
    source $HOME/.local/local
else
    #do-echo "Harmless! [$me] no local-env loaded from '$HOME/.local/local', silent by `touch $HOME/.local/local`!"
fi


# Cheat:
# - Don't use the python version
# - Install download the bin from https://github.com/cheat/cheat/releases
if is-callable cheat; then
	export CHEAT_CONFIG_PATH="$HOME/.cheat.yml"
	# Using config to support multiple dirs
	#export DEFAULT_CHEAT_DIR=$HOME/dotwiki/cheat
	if is-callable fzf; then
		export CHEAT_USE_FZF=true
	fi
fi

# PS1 {{{2
#parse_git_branch() {
#     git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/ (\1)/'
#}
#export PS1="\[\033[32m\]\W\[\033[31m\]\$(parse_git_branch)\[\033[00m\] $ "


# alias: pwd, dict, sharepatch {{{2
## Cause fail: cd $(pwd)
#alias pwd=" pwd | sed 's/^/ /g'"
#alias pwd=' pwd -L'

# https://stackoverflow.com/questions/12996397/command-not-found-when-using-sudo
alias mysudo='sudo -E env "PATH=$PATH"'
alias myssh_tunnel='AUTOSSH_POLL=5 AUTOSSH_FIRST_POLL=3 autossh -M 0 -o "ServerAliveInterval 10" -o "ServerAliveCountMax 2" -o "TCPKeepAlive=yes" -o "ConnectTimeout=10" -N -v'
alias myssh='AUTOSSH_POLL=5 AUTOSSH_FIRST_POLL=3 autossh -M 0 -o "ServerAliveInterval 10" -o "ServerAliveCountMax 2" -o "TCPKeepAlive=yes" -o "ConnectTimeout=10"'
alias motd='run-parts /etc/update-motd.d/'
alias compdb='compiledb -S -n make -j$(grep -c ^processor /proc/cpuinfo) -C sysinit'
alias vimdiff='icdiff --line-numbers '


### Get last command output as new command input
### vi `o`
o() { cat /tmp/o }


## Re-eval last cmd, apply <output> to the given command
#
# oo                 Capture previous command
# oo [--] <cmd>      Execute <cmd> once per output line
# oo -m [--] <cmd>   Execute <cmd> with all output lines
# oo show            Show captured output
# oo info            Describe last capture
# oo -h              Show help (exit 1)
#
oo() {
    local output=/tmp/o
    local cmd cmd_status line count=0
    local mode=each
    local -a lines history_lines

    case "$1" in
        -h|--help)
            cat <<'EOF'
Usage:
  oo                  Capture previous command
  oo [--] <cmd>       Execute <cmd> once per output line
  oo -m [--] <cmd>    Execute <cmd> with all output lines
  oo show             Show captured output
  oo info             Describe last capture
  oo -h               Show help (exit 1)

Examples:
  git diff --name-only | sort -u
  oo git add

  git diff --name-only
  oo -m git add
EOF
            return 1
            ;;

        show)
            [[ -f $output ]] && cat "$output" || {
                print "No captured output."
                return 1
            }
            return
            ;;

        info)
            [[ -f $output ]] || {
                print "No captured output."
                return 1
            }
            print "Output: $output"
            print "Lines:  $(wc -l < "$output")"
            print "Size:   $(du -h "$output" | awk '{print $1}')"
            return
            ;;
    esac

    if [[ "$1" == "-m" ]]; then
        mode=multi
        shift
    fi

    # `--` separates oo's options from the command; do not execute it.
    if [[ "$1" == "--" ]]; then
        shift
    fi

    # Get previous history command, skipping oo invocations
    history_lines=("${(@f)$(fc -ln -20 -1)}")

    for (( i=${#history_lines}; i>=1; i-- )); do
        [[ "${history_lines[i]}" == (oo|vi|vim|nvim|vimdiff|less|more|most|man|top|htop|btop|lazygit|tig|gitui|ranger|yazi|nnn|lf|mc|nmtui|alsamixer|tmux|zellij|fzf|sk|navi|gdb)(|\ *)* ]] && continue
        cmd=${history_lines[i]}
        break
    done

    [[ -n "$cmd" ]] || {
        print -P "%F{red}No previous command found.%f"
        return 1
    }

    print -P "%F{cyan}▶%f $cmd"

    # Execute and capture stdout
    eval "$cmd" > "$output"
    cmd_status=$?

    cat "$output"

    print -P "%F{dim}────────────────────────────%f"

    # Stop if capture command failed
    if (( cmd_status != 0 )); then
        print -P "%F{red}✗ Command failed (exit $cmd_status). Skipping processing.%f"
        return $cmd_status
    fi

    print -P "%F{green}✓ Captured:%f $output"

    (( $# == 0 )) && return 0

    # Process output
    print -P "%F{yellow}▶%f Processing ($mode): $*"

    if [[ "$mode" == each ]]; then
        while IFS= read -r line || [[ -n "$line" ]]; do
            [[ -n "$line" ]] || continue

            (( count++ ))

            [[ "$line" == "~/"* ]] && line="$HOME/${line#\~/}"
            print -P "%F{cyan}▶%f $* ${(q)line}"
            "$@" "$line"
            cmd_status=$?

            if (( cmd_status != 0 )); then
                print -P "%F{red}✗ Failed at line $count (exit $cmd_status):%f $line"
                print -P "%F{red}✗ Stopped. Remaining lines skipped.%f"
                return $cmd_status
            fi
        done < "$output"

    else
        lines=("${(@f)$(< "$output")}")
        (( ${#lines} )) || return 0

        count=${#lines}

        "$@" "${lines[@]}"
        cmd_status=$?

        if (( cmd_status != 0 )); then
            print -P "%F{red}✗ Batch processing failed (exit $cmd_status).%f"
            return $cmd_status
        fi
    fi

    print -P "%F{green}✓ Processed $count item(s).%f"
}


# Fzf select a file and saves its full path to /tmp/o.
fr() {
  local root selected
  root=$(git rev-parse --show-toplevel) || return 1
  selected=$(rg --files --hidden -g '!.git' "$root" | fzf)
  [[ -n "$selected" ]] || return
  printf '%s\n' "$selected" | tee /tmp/o
}

### Alias: ssh -t server "tmux new -As default"
# sshtx server
# sshtx -J jump-svr server
sshtx() {
    local proxy_opts=()

    while getopts ":J:h" opt; do
        case "$opt" in
            J)
                proxy_opts=(-J "$OPTARG")
                ;;
            h)
                echo "Usage: sshtx [-J proxy-host] <server> [tmux-session]"
                return 1
                ;;
            \?)
                echo "Unknown option: -$OPTARG"
                return 1
                ;;
            :)
                echo "Option -$OPTARG requires an argument"
                return 1
                ;;
        esac
    done
    shift $((OPTIND - 1))

    if [[ -z "$1" ]]; then
        echo "Usage: sshtx [-J proxy-host] <server> [tmux-session]"
        return 1
    fi

    local server="$1"
    local session="${2:-default}"

    local ssh_cmd=ssh
    command -v autossh >/dev/null 2>&1 && ssh_cmd=autossh

    local opts=(
        -o ServerAliveInterval=10
        -o ServerAliveCountMax=2
        -o TCPKeepAlive=yes
        -o ConnectTimeout=10
        -t
    )

    if [[ "$ssh_cmd" == "autossh" ]]; then
        opts=(-M 0 "${opts[@]}")
    fi

    "$ssh_cmd" \
        "${opts[@]}" \
        "${proxy_opts[@]}" \
        "$server" \
        "tmux new -As '$session'"
}


znewtab() {
    # Current tab position (0-based)
    local cur
    cur=$(zellij action current-tab-info --json | jq -r '.position')

    # Number of tabs before creating the new one
    local total
    total=$(zellij action list-tabs --json | jq 'length')

    # Create the new tab (becomes the last/current tab)
    zellij action new-tab "$@"

    # Move it left until it's after the original tab
    local moves=$(( total - cur - 1 ))
    for ((i=0; i<moves; i++)); do
        zellij action move-tab left
    done
}

### Alias: ssh -t server "cd <dir> && exec nvim "
rvi() {
    local base_root="${RVIM_HOME:-$HOME/workref}"
    local state_file="$HOME/.rvi_state"

    # STRICT defaults (no shared semantic space)
    local DEFAULT_SERVER="work"
    local DEFAULT_PROJECT="fortios"

    local server=""
    local project=""

    # -------------------------
    # load state safely
    # -------------------------
    if [[ -f "$state_file" ]]; then
        local json
        json=$(cat "$state_file")
        # Extract value from key:value pair, avoiding cross-contamination
        server="${json#*'"server"':}"
        server="${server%%,*}"
        server="${server#*\"}"
        server="${server%\"*}"

        project="${json#*'"project"':}"
        project="${project%%,*}"
        project="${project#*\"}"
        project="${project%\"*}"
    fi

    # -------------------------
    # enforce strict fallback separation
    # -------------------------
    [[ -z "$server" ]] && server="$DEFAULT_SERVER"
    [[ -z "$project" ]] && project="$DEFAULT_PROJECT"

    # -------------------------
    # parse args
    # -------------------------
    if [[ "${1:-}" == "-s" ]]; then
        server="$2"
        shift 2
    fi

    if [[ -n "${1:-}" && "$1" == *@* ]]; then
        server="${1%@*}"
        project="${1#*@}"
        shift

    elif [[ -n "${1:-}" && "$1" != -* ]]; then
        project="$1"
        shift
    fi

    # -------------------------
    # FINAL HARD SAFETY (CRITICAL)
    # prevent cross-domain contamination
    # only trigger if we loaded from state AND values are swapped
    # -------------------------
    if [[ -f "$state_file" ]]; then
        case "$server" in
            "$DEFAULT_PROJECT"|"$DEFAULT_SERVER")
                # server matches a project name but we're in server slot — state corrupted
                rm -f "$state_file"
                server="$DEFAULT_SERVER"
                ;;
        esac

        case "$project" in
            "$DEFAULT_SERVER"|"$DEFAULT_PROJECT")
                # project matches a server name but we're in project slot — state corrupted
                rm -f "$state_file"
                project="$DEFAULT_PROJECT"
                ;;
        esac
    fi

    # -------------------------
    # validate project ONLY
    # -------------------------
    case "$project" in
        */*|..*)
            echo "[rvi] invalid project name: $project" >&2
            return 1
            ;;
    esac

    # -------------------------
    # persist state
    # -------------------------
    mkdir -p "$(dirname "$state_file")"
    printf '{"server":"%s","project":"%s"}\n' \
        "$server" "$project" > "$state_file"

    # -------------------------
    # execute
    # -------------------------
    local remote_path="$base_root/$project"
    local cmd="cd -- \"$remote_path\" && exec nvim"

    for a in "$@"; do
        printf -v escaped '%q' "$a"
        cmd+=" $escaped"
    done

    ssh -t "$server" "$cmd"
}



rcmd() {
    local target=""
    local dryrun=0

    # ---------------------------------------
    # parse flags (order-independent, scan full list)
    # ---------------------------------------
    local -a remaining
    remaining=()
    while (( $# > 0 )); do
        case "$1" in
            -t)
                target="$2"
                shift 2
                ;;
            -n|--dryrun)
                dryrun=1
                shift
                ;;
            -h|--help)
                cat <<'EOF'
Usage:
  rcmd [-t <server>] [-n] <command-string>
  rcmd [-t <server>] [-n] <command...>

Wrapper:
  -t <server>     run remotely
  -n              dry-run
EOF
                return 0
                ;;
            *)
                remaining+=("$1")
                shift
                ;;
        esac
    done

    (( ${#remaining[@]} == 0 )) && {
        echo "rcmd: missing command" >&2
        return 1
    }

    # ---------------------------------------
    # build command
    # ---------------------------------------
    local cmd

    if (( ${#remaining[@]} == 1 )); then
        cmd="${remaining[1]}"
    else
        printf -v cmd '%q ' "${remaining[@]}"
        cmd="${cmd% }"
    fi

    # ---------------------------------------
    # dry-run
    # ---------------------------------------
    if (( dryrun )); then
        echo "[rcmd] dry-run"
        echo "mode: ${target:+remote }${target:-local}"
        [[ -n "$target" ]] && echo "server: $target"
        echo
        echo "$cmd"
        return 0
    fi

    # ---------------------------------------
    # execute
    # ---------------------------------------
    if [[ -n "$target" ]]; then
        # Remote: %q-escape so spaces survive local→remote expansion
        local remote_cmd
        if (( ${#remaining[@]} == 1 )); then
            printf -v remote_cmd '%q' "${remaining[1]}"
        else
            # join first, then escape so spaces survive local→remote expansion
            local joined
            printf -v joined '%q ' "${remaining[@]}"
            joined="${joined% }"
            printf -v remote_cmd '%q' "$joined"
        fi
        ssh -t "$target" "bash -lc $remote_cmd"
    else
        # Local: use -- so spaces don't break bash -lc
        bash -lc -- "$cmd"
    fi
}



# Reverse the arguments by '-r':
#   It now natively supports any command that expects the destination as the final argument
#   (such as mv, cp, ln, rsync, scp, and tar).
revcmd() {
    (( $# == 0 )) && {
        cat <<'EOF'
Usage:
  revcmd <cmd> <src...> <dst>
      Native command syntax.

  revcmd <cmd> <dst> <src...> --rev
      Reverse source/destination order.

Wrapper flags (any position):
  --rev, -r        reverse src/dst order
  --dryrun, -n    dry-run
  --help, -h      show this help

Supported commands:
  mv, cp, ln, rsync, scp
EOF
        return 0
    }

    local rev=0 dryrun=0
    local cmd=""

    # Two-pass: first collect wrapper flags and identify cmd
    local -a args_to_parse
    args_to_parse=("$@")

    # Pass 1: find cmd (first non-flag) and collect flags
    local -a remaining
    remaining=()
    local found_cmd=0
    for arg in "${args_to_parse[@]}"; do
        if (( ! found_cmd )) && [[ "$arg" != -* ]]; then
            cmd="$arg"
            found_cmd=1
        elif [[ "$arg" == -* ]]; then
            case "$arg" in
                --rev|-r)  rev=1 ;;
                --dryrun|-n) dryrun=1 ;;
                --help|-h)
                    cat <<'EOF'
Usage:
  revcmd <cmd> <src...> <dst>
      Native command syntax.

  revcmd <cmd> <dst> <src...> --rev
      Reverse source/destination order.

Wrapper flags (any position):
  --rev, -r        reverse src/dst order
  --dryrun, -n    dry-run
  --help, -h      show this help

Supported commands:
  mv, cp, ln, rsync, scp
EOF
                    return 0
                    ;;
                -?*)
                    echo "revcmd: unknown flag: $arg" >&2
                    return 1
                    ;;
            esac
        else
            remaining+=("$arg")
        fi
    done

    [[ -z "$cmd" ]] && {
        echo "revcmd: missing command" >&2
        return 1
    }

    # Build final command
    local -a final
    if (( rev )); then
        if (( ${#remaining[@]} < 1 )); then
            echo "Error: missing source or destination" >&2
            return 1
        fi
        # --rev: first remaining is dst, rest are sources
        local dst="${remaining[1]}"
        local -a sources
        sources=()
        for ((i=2; i<=${#remaining}; i++)); do
            sources+=("${remaining[$i]}")
        done
        final=("$cmd" "${sources[@]}" "$dst")
    else
        final=("$cmd" "${remaining[@]}")
    fi

    if (( dryrun )); then
        # Show: what user typed  →  what will run
        local orig_str dryrun_str
        printf -v orig_str '%q ' "$cmd" "${remaining[@]}"
        orig_str="${orig_str% }"
        printf -v dryrun_str '%q ' "${final[@]}"
        dryrun_str="${dryrun_str% }"
        if (( rev )); then
            printf '[dryrun] %s  →  %s\n' "$orig_str" "$dryrun_str"
        else
            printf '[dryrun] %s\n' "$orig_str"
        fi
    else
        "${final[@]}"
    fi
}


## pip3 install thefuck --user
#if command -v thefuck &> /dev/null; then
#	alias x=thefuck
#else
#	echo "Install theFuck: pip3 install --user thefuck"
#fi

is-callable eclipse && { alias eclipse="env SWT_GTK3=0 $HOME/tools/eclipse/eclipse &> /dev/null &"; }
is-callable xnview && { alias xnview="nohup $HOME/tools/XnView/XnView &> /dev/null &"; }
is-callable tmux && { alias tmuxkill="tmux ls | grep -v attached | cut -d: -f1 | xargs -r -I{} tmux kill-session -t {}"; }
is-callable meson && { alias mbuild="meson setup builddir && ninja -C builddir && find builddir -maxdepth 1 -type f -executable"; }
#alias sharepatch="cp patch.diff ~/share/.; cp fgtcoveragebuild.tar.xz ~/share/.; cp ../doc/checklist.txt ~/share/."

# fake sudo vim ~/root/etc/hosts
#    ln -s /drives/c/Windows/System32/drivers/ ./root

# Use these lines to enable search by globs, e.g. gcc*foo.c
#bindkey "^R" history-incremental-pattern-search-backward
#bindkey "^S" history-incremental-pattern-search-forward

# function foreground-vi {{{2
# This will make C-z on the command line resume vi again, so you can toggle between them easily
foreground-vi() {
  fg %vi
}
zle -N foreground-vi
bindkey '^Z' foreground-vi

# # Try zman fc or zman HIST_IGNORE_SPACE! (Use n if the first match is not what you were looking for.)
# zman() {
#   PAGER="less -g -s '+/^       "$1"'" man zshall
# }

# cd -<TAB>                 use dirs to display the dirstack,
# zmv '(*).lis' '$1.txt'    dry-run mode -n

unsetopt correct_all
unsetopt nomatch


#is-callable direnv && { eval "$(direnv hook zsh)"; }
is-callable rustc && { export RUST_SRC_PATH=$(rustc --print sysroot)/lib/rustlib/src/rust/src/; }

# Setup env vars {{{1
#
# ENV-TERM {{{2
# Customize to your needs...
# Tmux recognize
export TERM=xterm-256color
export EDITOR='nvim'
export VISUAL='nvim'

export LIBVIRT_DEFAULT_URI="qemu:///system"
export PERL_LOCAL_LIB_ROOT="$PERL_LOCAL_LIB_ROOT:$HOME/perl5";
export PERL_MB_OPT="--install_base $HOME/perl5";
export PERL_MM_OPT="INSTALL_BASE=$HOME/perl5";
export PERL5LIB="./lib:$HOME/perl5/lib:$PERL5LIB";
alias  perldoctest='perl -MTest::Doctest -e run'

[ -f  $HOME/.cargo/env ] && source $HOME/.cargo/env
export CARGO_TARGET_DIR="$HOME/.cargo/target";

# used develop {{{2
if $conf_fort ; then
    export USESUDO=$(which sudo)
    export FORTIPKG=$HOME/fortipkg
fi


# Use it later
if command -v nvim &> /dev/null; then
    if [[ "$var_InDocker" = "1" ]]; then
        echo "Welcome Docker dev-env, initial [neovim] ..."
        nvim --headless -c "PlugUpdate" -c "qa!"              > /dev/null 2> /dev/null
        nvim --headless -c "UpdateRemotePlugins" -c "qa!"     > /dev/null 2> /dev/null
        nvim --headless -c "qa!"                              > /dev/null 2> /dev/null
    fi
fi


## https://unix.stackexchange.com/questions/103898/how-to-start-tmux-with-attach-if-a-session-exists
##   Avoid nestted when `sudo -s` (which would dutifully load my .bashrc again and double nest),
## https://superuser.com/questions/48783/how-can-i-pass-an-environment-variable-through-an-ssh-command
##   Pass TMUX to remote to avoid ssh tmux-nested
##     ~/.ssh/config (locally)
##        SendEnv TMUX
##     /etc/ssh/sshd_config (on the remote end)
##        AcceptEnv TMUX
#if [ -z "$TMUX" ] && [ ${UID} != 0 ]; then
#    tmux new-session -A -s default
#fi

# Disable warning messsage:
#   WARNING: gnome-keyring:: couldn't connect to: /run/user/1000/keyring-s99rSr/pkcs11: Connection refused
unset GNOME_KEYRING_CONTROL

# fzf {{{2
if ! command -v fzf &> /dev/null; then
	if [ -f "$HOME/.fzf/bin/fzf" ]; then
		mkdir -p "$HOME/bin"
		ln -s "$HOME/.fzf/bin/fzf" "$HOME/bin/fzf"
	fi
fi

if command -v fzf &> /dev/null; then
	# https://github.com/junegunn/fzf/issues/1625
	#   fzf acts like an interactive filter. Default search program is find, but can be changed via FZF_DEFAULT_COMMAND
	if command -v rg &> /dev/null; then
		export FZF_DEFAULT_COMMAND='rg --files --hidden --follow'
		# To apply the command to CTRL-T as well: avoid cd **<TAB>, vi **<TAB> fail
		export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
	fi

	# fzf: global config {{{3
	_FZF_OPT='--header "Accept:C-y Toggle:C-/ Select:<tab> C-np|A-np"'
	_FZF_OPT+=' --multi'
	_FZF_OPT+=' --reverse'
	_FZF_OPT+=' --bind=ctrl-q:select-all,ctrl-p:up,ctrl-n:down,alt-p:preview-up,alt-n:preview-down'
	_FZF_OPT+=' --bind="ctrl-y:accept"'
	_FZF_OPT+=' --bind "ctrl-/:toggle-preview"'

	if command -v batcat &> /dev/null; then
	    _FZF_OPT+=' --preview "batcat --color=always --style=numbers,header --line-range :500 {} 2> /dev/null"'
	else
	    _FZF_OPT+=' --preview "cat --style=numbers --color=always --line-range :500 {} 2> /dev/null"'
	fi

	_FZF_OPT+=' --ansi '
	_FZF_OPT+=' --preview-window "wrap"'
	_FZF_OPT+=' --color fg:-1,bg:-1,hl:178,fg+:3,bg+:233,hl+:220'
	_FZF_OPT+=' --color info:150,prompt:110,spinner:150,pointer:167,marker:174'

	export FZF_DEFAULT_OPTS="${_FZF_OPT}"
	export FZF_CTRL_R_OPTS=" --preview-window 'up:3:hidden:wrap'    ${_FZF_OPT}"
    export FZF_CTRL_T_OPTS=" --preview-window 'down:3:nohidden:wrap' ${_FZF_OPT}"
    export FZF_ALT_C_OPTS="  --preview 'tree -C {}'    ${_FZF_OPT}"

	# see zplugin-init.zsh with Turbo Mode
	[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh
fi

# Vi keybinding
#bindkey -v

# if command -v vim &> /dev/null; then
#   export MANPAGER="vim -c 'set wrap' -c MANPAGER -"
#   export MANWIDTH=999
# fi

# Don't use nvimpager:
# - can't support tmux-vim-jump
# - can't support git log color
## Install:
##   sudo apt-get install pandoc
##   git clone https://github.com/lucc/nvimpager.git
##   cd nvimpager && make PREFIX=$HOME/.local install
##export MANPAGER=nvimpager


# tmux-zsh-environment.plugin
# https://github.com/MikeDacre/tmux-zsh-environment/blob/master/tmux-zsh-environment.plugin.zsh
#
#   git clone https://github.com/MikeDacre/tmux-zsh-environment.git ${ZSH_CUSTOM:=~/.oh-my-zsh/custom}/plugins/tmux-zsh-environment
#       Share environmental variables more seamlessly between tmux and ZSH
#       https://github.com/MikeDacre/tmux-zsh-environment
#       Usage:
#          Publish a var: $ tmux set-env name2 wilson2
#          Check at another shell (<enter> to tigger hook-cmd): $ echo $name2
#######################################################################
#                    Tmux ZSH Environment Sharing                     #
#######################################################################
# Don't run if @delphij's version is running
[[ -n "$ZSH_TMUX_AUTOREFRESH" ]] || ZSH_TMUX_AUTOREFRESH=false

if "$ZSH_TMUX_AUTOREFRESH"; then
    return
fi

# Control running with TMUX_ZSH_SYNC
[[ -n "$TMUX_ZSH_SYNC" ]] || TMUX_ZSH_SYNC=true

if ! "$TMUX_ZSH_SYNC"; then
    return
fi

# Do nothing at all if we are not in tmux, second test is needed in
# case of an ssh session being run from within tmux, which could result
# in $TMUX from the parent session being set without tmux being
# connected.
if [ -n "$TMUX" ] && tmux ls >/dev/null 2>/dev/null; then
    # Update shell environment from variables, don't unset
    _tmux_zsh_env__preexec() {
        eval "$(tmux show-environment -s | grep -v "^unset")"
    }

    # Add the function as a precmd, to be run at every new prompt
    autoload -Uz add-zsh-hook
    #add-zsh-hook precmd _zsh_title__preexec
    add-zsh-hook precmd _tmux_zsh_env__preexec
fi
#######################################################################

export LFTP_ATCMD="lftp --norc -c 'open -u ftpuser,ftpuser 172.16.80.139; set ftp:ssl-allow off; set xfer:clobber on; set ssl:verify-certificate no;'"

