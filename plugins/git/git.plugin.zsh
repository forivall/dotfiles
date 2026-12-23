#!/usr/bin/env zsh
# This file defines a couple of git aliases and bash completions for a number
# of git scripts
__zsh_forivall_git_plugin_location=$0:A
__zsh_forivall_git_plugin_location=${__zsh_forivall_git_plugin_location%/*}
PATH="$PATH:${__zsh_forivall_git_plugin_location}/bin"
if $IS_OSX ; then
  PATH="$PATH:${__zsh_forivall_git_plugin_location}/bin-osx"
fi

__approxidate_venv="$__zsh_forivall_git_plugin_location/.venv/bin/python3"

# use `uv sync` in the `plugins/git` directory to enable these aliases
alias approxidate="$__approxidate_venv -c \"import sys; from approxidate import approx; print(approx(' '.join(sys.argv[1:]), relative_to=approx('now')))\""
alias approxidt="$__approxidate_venv -c \"import sys; from datetime import datetime; from approxidate import approx; print(datetime.fromtimestamp(approx(' '.join(sys.argv[1:]), relative_to=approx('now'))))\""
alias approxidiff="$__approxidate_venv -c \"import sys; from approxidate import approx; now=approx('now'); (lambda a,b='now':print(int(approx(a, relative_to=now)) - int(approx(b, relative_to=now))))(*sys.argv[1:])\""

# GIT_CONTRIB_ROOT="/usr/share/doc/git/contrib"
GIT_CONTRIB_ROOT="/usr/share/git"
if $IS_OSX ; then
  GIT_REALPATH="$(readlink -f "$(whence -p git)")"
  GIT_CONTRIB_ROOT="${GIT_REALPATH%/bin/git}/share/git-core/contrib"
fi
export GH_EXPERIMENTAL_PROMPTER=true

compdef git-addg=rg
# for alias in g ga gap gam gcb gcm gco gcp gcs gcsb gd gds gdd gdds ge gf gfo gitify gg gl gla glf glfg glg glga glgs glgas gp gpr gprs gps gst gti gts gtv gtl gwip gunwip ; do
#   whence $alias && echo "warning: $alias already set"
# done

# alias git-blameview="perl /usr/share/doc/git/contrib/blameview/blameview.perl"
# alias git-new-workdir="sh /usr/share/doc/git/contrib/workdir/git-new-workdir"
#
alias git-new-workdir="$GIT_CONTRIB_ROOT/workdir/git-new-workdir"
# alias gitview="python /usr/share/doc/git/contrib/gitview/gitview"
alias gitview="/usr/share/git/gitview/gitview"

alias g=git

alias gitu='delta --tui'
alias deltui='delta --tui'

# alias ga='git add'
alias gap='git addp'
alias gau='git addu'
alias gam='git amend'
alias gdu='git diffu'

# alias gcb='git checkout -b'
alias gcm='git commit'
# alias gco='git checkout'
alias gcop='git checkoutp'
alias gcob='git checkout-branch'
alias gcoB='git checkout-branch -B'
alias gcobp='git checkout-branch --prefix'
alias gcor='git checkout-recent'
alias gsco='git stashed checkout'
# alias gcp='git cherry-pick'
alias gcpc='git cherry-pick --continue'
alias gcps='git cherry-pick --skip'
alias gsi='git switch'
alias gsd='git switch --detach'
alias gsb='git switch -c'
alias gsic='git switch --create'
alias gre='git restore'
alias grp='git restorep'
alias gres='git restore --source'

# alias gd='git diff'
alias gds='git diff --staged'
alias gdd='git delta diff'
alias gdp='git diffp'
alias gdds='git delta diff --staged'
(( ${+functions[forgit::diff]} )) && alias gdc="forgit::diff --cached"

alias gf='git fetch'
alias gfo='git fetch origin'
alias gfa='git fetch --all'

alias ggp="git grep-pretty"

if (( ${+functions[forgit::log]} )); then # []
    alias gl="forgit::log"
    alias gla="forgit::log --all $(git config get log.allExcludes)"
    alias glaa="forgit::log --all"
fi
alias glsf='git ls-files'
alias glg="git l3"
alias glga="git l3 --all"
alias glgs="git l3 --stat"
alias glgas="git l3 --all --stat"
alias gll='ogl'
alias glla='ogl --all'

alias gmt='git mergetool'

alias gp='git pull'
alias gpr='git pull --rebase'
alias gprs='git pull --rebase --autostash'
alias gps='git push'

alias grbc='git rebase --continue'
alias grbs='git rebase --skip'
alias gst="git st"

alias gti="git"
alias gtv='git tag | sort -V'
alias gtl='gtl(){ git tag --sort=-v:refname -n -l "${1}*" }; noglob gtl'

# alias ge="git each"
ge() {
  local first; first="$1"
  if whence "$first" >/dev/null 2>/dev/null ; then
    shift
  else
    first=git
  fi
  for d in */.git; do e="${d%/.git}"; echo "${fg[yellow]}❯ ${fg[cyan]}$d$reset_color" >&2; (cd "$d"; "$first" "$@"); done;
}

# t is in a terrible place in querty, and I often hit space first
# TODO: switch keyboard layouts.
function zlegitypo() {
  emulate -L zsh
  setopt extendedglob

  local MATCH
  LBUFFER=${LBUFFER#(#m)gi t}
  if [[ -n "$MATCH" ]]; then
    LBUFFER="git $LBUFFER"
  else
    LBUFFER=${LBUFFER#(#m)gti }
    if [[ -n "$MATCH" ]]; then
      LBUFFER="git $LBUFFER"
    fi
  fi

  MATCH=
  if [[ $LBUFFER = "git "* ]]; then
    LBUFFER=${LBUFFER#(#m)git * stahs}

    if [[ -n "$MATCH" ]]; then
      LBUFFER="${MATCH%stahs}stash$LBUFFER"
    fi
  fi
}
autoload -U add-zle-hook-widget
add-zle-hook-widget -Uz line-finish zlegitypo

function zlegitwtcd() {
  emulate -L zsh
  setopt extendedglob

  local MATCH
  LBUFFER=${LBUFFER#(#m)git wt cd }
  if [[ -n "$MATCH" ]]; then
    LBUFFER="cd $LBUFFER"
    return
  fi

  LBUFFER=${LBUFFER#(#m)git worktree cd }
  if [[ -n "$MATCH" ]]; then
    LBUFFER="cd $LBUFFER"
  fi
}
add-zle-hook-widget -Uz line-finish zlegitwtcd

# TODO: modify and put this in my gitignore
# alias gwip='git add -A; git rm $(git ls-files --deleted) 2> /dev/null; git commit --no-verify --no-gpg-sign -m "--wip-- [skip ci]"'
# alias gunwip='git log -n 1 | grep -q -c "\-\-wip\-\-" && git reset HEAD~1'

GIT_SSH_AGENT_CHECK=(ssh-add -l)
GIT_SSH_AGENT_ADD=(ssh-add)

# ssh-add works fine if envoy is started in ssh-agent mode
# GIT_SSH_AGENT_CHECK=(envoy -l)
# GIT_SSH_AGENT_ADD=(envoy -a)

autoload -Uz git-worktree-rm--interactive
autoload -Uz ogl

__git_worktree_relative_py='
import sys
import os.path
for line in sys.stdin:
  if line.startswith("worktree "):
    target = line[9:].rstrip()
    rel = os.path.relpath(target)
    print("worktree", rel if len(rel) < len(target) else target)
  else:
    sys.stdout.write(line)
'
__git_wt_directories='git worktree list --porcelain | python3 -c "$__git_worktree_relative_py"'
zstyle ':completion::complete:git-wt-cd:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-wt-lock:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-wt-move:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-wt-mv:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-wt-remove:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-wt-rm:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-wt-unlock:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-worktree-cd:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-worktree-lock:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-worktree-move:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-worktree-mv:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-worktree-remove:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-worktree-rm:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:git-worktree-unlock:*:directories' command "$__git_wt_directories"
zstyle ':completion::complete:cd:*:directories' command "$__git_wt_directories"

# zstyle ':completion:git-worktree-lock:*:directories'
zstyle ':completion:*:*:git-wt-cd:*:*' menu yes select
zstyle ':completion:*:*:git-worktree-cd:*:*' menu yes select
zstyle ':completion:*:*:git-wt-cd:*:*' insert automenu
zstyle ':completion:*:*:git-worktree-cd:*:*' insert automenu
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories __git_worktrees

bindkey -M menuselect '^M' .accept-line

___git_first_run=true
function git() { # also put these in git-aliases for autocomplete
  local a;
  if [[ $___git_first_run && "$1" =~ "clone|fetch|fetch-pack|pull|push|send-pack" ]] ; then
    ___git_first_run=false

    if ! $IS_OSX && ! $GIT_SSH_AGENT_CHECK >/dev/null; then
      $GIT_SSH_AGENT_ADD
    fi
  fi

  local cont=true
  local gitcommand gitcommandopts
  local opts
  opts=()
  while $cont && (( $# > 0 )); do
  cont=false
  case "$1" in
    --no-pager) opts+=($1); shift; ; cont=true ;;
    -*) opts+=($1 $2); shift; (( $# > 0 )) && shift; cont=true ;;
    fancy) shift;
      local pager=($(git "${opts[@]}" config core.pager || echo -n "less"))
      git -c color.diff=always "${opts[@]}" "$@" | diff-so-fancy | $pager
      return
      ;;
    delta) shift;
      local deltaw="deltaw"
      while (( $# > 0 )); do
        case "$1" in
          --color-only) ;&
          --config=*) ;&
          --dark) ;&
          --default-language) ;&
          --detect-dark-light) ;&
          --diff-highlight) ;&
          --diff-so-fancy) ;&
          --diff-stat-align-width=*) ;&
          --file-transformation) ;&
          --hyperlinks) ;&
          --inspect-raw-lines) ;&
          --color-moved) ;&
          --keep-plus-minus-markers) ;&
          --light) ;&
          --line-buffer-size) ;&
          --line-fill-method) ;&
          --list-languages) ;&
          --list-syntax-themes) ;&
          --max-line-distance) ;&
          --max-syntax-highlighting-length) ;&
          --max-line-length) ;&
          --navigate) ;&
          --file-modified-label) ;&
          --no-gitconfig) ;&
          --pager) ;&
          --paging) ;&
          --parse-ansi) ;&
          --raw) ;&
          --relative-paths) ;&
          --right-arrow) ;&
          --syntax-theme=*) ;&
          --tabs) ;&
          --true-color=*) ;&
          --true-color) ;&
          --max-line-distance) ;&
          --word-diff) ;&
          --wrap-max-lines) ;&
          --wrap-right-percent=*)
            deltaw+=" $1"; shift ;;
          *) break ;;
        esac
      done
      if (( $# == 0 )) || [[ $1 == -* ]] || [[ $1 == @* ]] || ! command git --list-cmds=main,others,alias | rg "^$1\$" > /dev/null; then
        git -c core.pager="$deltaw" diff "${opts[@]}" "$@"
      else
        git -c core.pager="$deltaw" "${opts[@]}" "$@"
      fi
      return
      ;;
    diff|show|deltac|deltas|diffc|diffd|diffcd|showd|showd2) gitcommand=$1; shift;
      if ! ( (( $@[(Ie)--patch] )) || (( $@[(Ie)-p] )) ) && (
        (( $@[(Ie)--no-patch] )) ||
        (( $@[(Ie)--name-status] )) ||
        (( $@[(Ie)--name-only] )) ||
        (( $@[(Ie)--raw] )) ||
        (( $@[(Ie)--cumulative] )) ||
        (( $@[(Ie)--dirstat] )) ||
        (( $@[(Ie)--dirstat-by-file] )) ||
        (( $@[(Ie)--dirstat-by-file=*] )) ||
        (( $@[(Ie)--stat] )) ||
        (( $@[(Ie)--numstat] )) ||
        (( $@[(Ie)--shortstat] )) ||
        (( $@[(Ie)--summary] )) ||
        (( $@[(Ie)--compact-summary] ))
      ); then
        command git --no-pager "${opts[@]}" $gitcommand $@
      else
        command git "${opts[@]}" $gitcommand $@
      fi
      return
      ;;
    push) gitcommand=$1; shift;
      if ! (
          (( $@[(Ie)--dry-run] )) ||
          (( $@[(Ie)-n] )) ||
          (( $@[(Ie)--force] )) ||
          (( $@[(Ie)-f] ))
        ) && (
        (( $@[(Ie)--tags] ))
      ); then
        command git "${opts[@]}" push-tags $@
      else
        command git "${opts[@]}" $gitcommand $@
      fi
      return
      ;;
    stashed) shift;
      git stash save && git "${opts[@]}" "$@" && git stash pop
      return
      ;;
    wt) gitcommand=worktree; gitcommandopts=${#opts}; shift; cont=true; ;;
    sm) gitcommand=submodule; gitcommandopts=${#opts}; shift; cont=true; ;;
    sbt) gitcommand=subtree; gitcommandopts=${#opts}; shift; cont=true; ;;
    worktree|submodule|subtree) gitcommand=$1; gitcommandopts=${#opts}; shift; cont=true; ;;
  esac
  done

  if [[ -n $gitcommand ]]; then
    if (( $# == 0 )) ; then
      command git "${opts[@]:0:$gitcommandopts}" $gitcommand "${opts[@]:$gitcommandopts}"
      if (( $opts[(Ie)-h] )); then
        command git --no-pager config --get-regex '^alias\.'"$gitcommand"'-.*' | sd "^alias\.$gitcommand-(\S+)" "   or: git $gitcommand \$1  = "
      fi
    else
      local alias="$gitcommand-$1"
      if [[ $alias == worktree-cd ]]; then
        "$@"
      elif [[ $alias == worktree-do || $alias == worktree-each ]]; then
        shift
        if [[ $1 == -p ]]; then
          shift
          for d in $(git wt dirs); do (export DIRENV_LOG_FORMAT=; cd $d; prompt_pure_run_cmd -p "$@"); prompt_pure_reset_time; done
        else
          for d in $(git wt dirs); do (export DIRENV_LOG_FORMAT=; cd $d; prompt_pure_run_cmd "$@"); prompt_pure_reset_time; done
        fi
      elif [[ $alias == worktree-rm ]] && [[ $2 == '.' ]]; then
        shift
        shift
        local olddir=$PWD
        from-worktree
        command git "${opts[@]}" $alias $olddir "$@"
      elif git config --get alias.$alias > /dev/null; then
        shift
        command git "${opts[@]}" $alias "$@"
      else
        command git "${opts[@]:0:$gitcommandopts}" $gitcommand "${opts[@]:$gitcommandopts}" "$@"
      fi
    fi
  else
    command git "${opts[@]}" "$@"
  fi
}

_git-stashed() {
  _git "$@"
}

## aliases

ggjs() { gg "$@" -- '*.js' ; }
ggcs() { gg "$@" -- '*.coffee' ; }
ggb() {
  if (( $# < 1 )) ; then gg "$@" ; return 255; fi
  local arg1="$1"
  shift
  gg -I '\b'"$arg1"'\b' "$@" ;
}


git-get-logrefs() { git for-each-ref --format='%(refname)' refs/** | grep -E -v '(heads|remotes/[^/]+)/gh-pages|refs/stash' ; }

function git-on-those-days {
  local all; if [[ $1 == '--all' ]] ; then all=$1 ; shift ; fi
  local a; a="$1"; shift;
  local b; if (( $# > 0 )); then b="$1"; shift; fi
  git-on-this-day $all "$a $b" "$a $(( $b + 1 ))" "$@"
}

source "$__zsh_forivall_git_plugin_location/bin/git-on-this-day"
source "$__zsh_forivall_git_plugin_location/bin/git-watch-staged"

# source "$__zsh_forivall_git_plugin_location/completions.zsh"
source "$__zsh_forivall_git_plugin_location/gitify.zsh"

function zlegcor() {
  local branch len old
  if [[ $LBUFFER == 'gcor' || $LBUFFER == 'gcor '* ]]; then
    echo -n '\r\033[1B'
    branch=$(gcor --dry ${(z)${LBUFFER#gcor}})
    echo -n '\033['$(( ${#LBUFFER} ))'C'
    echo -n '\r\033[1A'
    if (( $? == 0 )) && [[ -n "$branch" ]]; then
      print -Pn ${PROMPT##*\${prompt_newline}}"${LBUFFER}";
      LBUFFER="gco $branch # $LBUFFER # git checkout $(git rev-parse --symbolic-full-name $branch)";
    else
      old="$LBUFFER"
      len=${#LBUFFER}
      LBUFFER="";
      print -Pn ${PROMPT##*\${prompt_newline}};
      printf "$old^[%${len}s" ''
    fi
  fi
}
add-zle-hook-widget -Uz line-finish zlegcor

function zlegcob() {
  local command len old
  if [[ $LBUFFER == 'gcob' ]]; then
    echo -n '\r\033[1B'
    command="$(gcob --dry ${(z)${LBUFFER#gcob}})"
    echo -n '\033['$(( ${#LBUFFER} ))'C'
    echo -n '\r\033[1A'
    if (( $? == 0 )) && [[ -n "$command" ]]; then
      print -Pn ${PROMPT##*\${prompt_newline}}"${LBUFFER}";
      LBUFFER="$command # $LBUFFER";
    else
      old="$LBUFFER"
      len=${#LBUFFER}
      LBUFFER="";
      print -Pn ${PROMPT##*\${prompt_newline}};
      printf "$old^[%${len}s" ''
    fi
  fi
}
add-zle-hook-widget -Uz line-finish zlegcob

if (( ${+commands[git]} )) && (( ${+commands[fzf]} )) && (( ${+commands[fzf-git-branch]} )); then
  function zlefzfgitswitch() {
    local branch
    if [[ $LBUFFER == 'gsi' || $LBUFFER == 'git switch' || $LBUFFER == 'gco' ]]; then
      echo
      echo -n '\033[1B'
      branch=$(fzf-git-branch)
      echo -n '\033['$(( ${#LBUFFER} +  2 ))'C'
      echo -n '\033[2A'
      if [[ "$branch" = 'remotes/'* ]]; then
        LBUFFER+=" --track"
      fi
      if [[ -z $branch && $LBUFFER == 'gco' ]]; then
        LBUFFER=''
        echo -n '\u005E\u005B   '
      else
        LBUFFER+=" $branch"
      fi

    fi
  }
  add-zle-hook-widget -Uz line-finish zlefzfgitswitch
fi
