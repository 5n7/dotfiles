bindkey -v
bindkey -M viins "jj" vi-cmd-mode

# zsh's vi-compatible backspace stops where insert mode started and leaves
# Delete unbound; vim's `backspace=indent,eol,start` does not.
bindkey -M viins "^?" backward-delete-char
bindkey -M viins "^[[3~" delete-char
bindkey -M vicmd "^[[3~" delete-char

# Unbound, a key that sends an escape sequence runs its ESC as vi-cmd-mode
# and replays the rest as vi commands, so Home then `X` deletes a character.
# Keys with no action get `beep`, silent under no_beep; binding
# `undefined-key` would unbind them.
typeset -A _esc_keys=(
    '^[[H' beginning-of-line
    '^[OH' beginning-of-line
    '^[[1~' beginning-of-line
    '^[[F' end-of-line
    '^[OF' end-of-line
    '^[[4~' end-of-line
    '^[[1;3D' backward-word
    '^[[1;5D' backward-word
    '^[[1;3C' forward-word
    '^[[1;5C' forward-word
    '^[[5~' beep
    '^[[6~' beep
    '^[[Z' beep
)
for key widget in "${(@kv)_esc_keys}"; do
    bindkey -M viins "$key" "$widget"
    bindkey -M vicmd "$key" "$widget"
done
unset _esc_keys key widget

# ghostty sends ^A for Cmd+Left.
bindkey -M viins "^A" beginning-of-line

autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M viins "^e" edit-command-line

# Text objects such as ci", da( and vi{.
autoload -Uz select-bracketed select-quoted
zle -N select-bracketed
zle -N select-quoted
for c in {a,i}{'(',')','[',']','{','}','<','>',b,B}; do
    bindkey -M viopp $c select-bracketed
    bindkey -M visual $c select-bracketed
done
for c in {a,i}{\',\",\`}; do
    bindkey -M viopp $c select-quoted
    bindkey -M visual $c select-quoted
done
unset c

# Hooked rather than `zle -N zle-keymap-select`, which omp.zsh and the deferred
# plugins would clobber since they load after this file.
autoload -Uz add-zle-hook-widget
keymap::cursor-shape() {
    case ${KEYMAP:-main} in
    vicmd | visual) print -n '\e[2 q' ;;
    *) print -n '\e[6 q' ;;
    esac
}
add-zle-hook-widget zle-keymap-select keymap::cursor-shape
add-zle-hook-widget zle-line-init keymap::cursor-shape
