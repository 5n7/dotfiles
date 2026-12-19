# Pre-rendered because HM's integration forks `fzf --zsh` every shell. The
# widgets below must stay after it to override fzf's ^T and ^R. They bind into
# viins explicitly because keymaps.zsh runs `bindkey -v` later, which relinks
# `main`.
if [[ -f "${XDG_CACHE_HOME:-$HOME/.cache}/fzf/init.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/fzf/init.zsh"
else
    source <(fzf --zsh)
fi

_fzf_dir_preview='[[ -f {}/README.md ]] && glow --style dark {}/README.md || eza -Ta --icons=always --git-ignore {}'

fzf::cd() {
    local dir=$(fd --hidden --type directory | fzf --preview "$_fzf_dir_preview")
    [[ -n "$dir" ]] || return
    printf -v BUFFER 'cd -- %q' "$dir"
    zle accept-line
}
zle -N fzf::cd
bindkey -M viins "^T" fzf::cd
bindkey -M vicmd "^T" fzf::cd

fzf::cd-ghq() {
    local dir=$(ghq list -p | fzf --preview "$_fzf_dir_preview")
    [[ -n "$dir" ]] || return
    printf -v BUFFER 'cd -- %q' "$dir"
    zle accept-line
}
zle -N fzf::cd-ghq
bindkey -M viins "^G" fzf::cd-ghq

fzf::cd-wt() {
    local dir record
    local -a worktrees=()
    # Finish Git before fzf starts; the pipeline can reset terminal input modes.
    while IFS= read -r -d '' record; do
        if [[ "$record" == 'worktree '* ]]; then
            worktrees+=("${record#worktree }")
        fi
    done < <(git worktree list --porcelain -z)
    ((${#worktrees[@]})) || return
    dir=$(
        print -r -N -- "${worktrees[@]}" | fzf --read0 --print0 --preview 'git -C {} log --color=always --date=relative --graph --pretty=format:"%C(auto)%h %s%d %C(green)(%cr) %C(bold blue)<%an>"'
    ) || return
    # The final NUL preserves trailing newlines through command substitution.
    dir=${dir%$'\0'}
    [[ -n "$dir" ]] || return
    printf -v BUFFER 'cd -- %q' "$dir"
    zle accept-line
}
zle -N fzf::cd-wt
bindkey -M viins "^W" fzf::cd-wt

fzf::ghpw() {
    local pr=$(gh pr list --limit 100 \
        --json number,title,headRefName,author \
        --template '{{range .}}{{printf "%v\t%v\t%v\t%v\n" .number .title .headRefName .author.login}}{{end}}' |
        fzf --preview 'gh pr view {1}' | awk '{print $1}')
    [[ -n "$pr" ]] || return
    BUFFER="ghpw $pr"
    zle accept-line
}
zle -N fzf::ghpw
bindkey -M viins "^P" fzf::ghpw

fzf::git-switch-branch() {
    local branch=$(git branch --format='%(refname:short)' | fzf --preview "git log --color=always --date=relative --graph --pretty=format:'%C(auto)%h %s%d %C(green)(%cr) %C(bold blue)<%an>' {}")
    [[ -n "$branch" ]] || return
    printf -v BUFFER 'git switch -- %q' "$branch"
    zle accept-line
}
zle -N fzf::git-switch-branch
bindkey -M viins "^B" fzf::git-switch-branch

fzf::history() {
    local cmd
    # $history keeps the newlines of multi-line commands that `history`
    # prints as a literal \n.
    cmd=$(print -rN -- "${(@v)history}" | fzf --read0 --print0 --no-sort +m --query "$LBUFFER") || return
    BUFFER=${cmd%$'\0'}
    CURSOR=$#BUFFER
}
zle -N fzf::history
bindkey -M viins "^H" fzf::history
# ^R too, replacing fzf-history-widget from the sourced integration: one widget
# behind both keys instead of two pickers that behave differently.
bindkey -M viins "^R" fzf::history
bindkey -M vicmd "^R" fzf::history

fzf::kill() {
    local pid=$(ps -fu "$UID" | sed 1d | fzf -m | awk '{print $2}')
    [[ -n "$pid" ]] && echo $pid | xargs kill -${1:-9}
}
zle -N fzf::kill
bindkey -M viins "^K" fzf::kill

fzf::open() {
    local file=$(fd --hidden --type file | fzf --preview "bat --color always --style header {}")
    [[ -n "$file" ]] || return
    # Run from the command line: a widget's stdin is /dev/null, not the tty.
    printf -v BUFFER '%s -- %q' "$EDITOR" "$file"
    zle accept-line
}
zle -N fzf::open
bindkey -M viins "^O" fzf::open
