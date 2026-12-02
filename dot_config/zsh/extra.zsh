# Managed with Claude. Sourced from the last line of ~/.zshrc (after Oh My Zsh).
# Order matters: fzf-tab -> tools -> fast-syntax-highlighting -> history-substring-search.

ZC=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}

# ── History ────────────────────────────────────────────────────────────────
HISTSIZE=200000
SAVEHIST=200000
setopt SHARE_HISTORY EXTENDED_HISTORY HIST_IGNORE_ALL_DUPS HIST_SAVE_NO_DUPS \
       HIST_FIND_NO_DUPS HIST_REDUCE_BLANKS HIST_IGNORE_SPACE HIST_VERIFY
# (a command starting with a space is not saved: handy for secrets)

# ── Oh My Zsh tool plugins (completions + aliases) ─────────────────────────
# The aws plugin would add <aws:profile> to the right prompt; starship already shows it.
SHOW_AWS_PROMPT=false
for _p in kubectl aws terraform docker gh; do
  [ -f "$ZSH/plugins/$_p/$_p.plugin.zsh" ] && source "$ZSH/plugins/$_p/$_p.plugin.zsh"
done; unset _p
if command -v terraform >/dev/null; then
  fpath+=("$ZSH/plugins/terraform"); autoload -Uz _terraform; compdef _terraform terraform
fi

# ── fzf-tab: Tab completion through fzf, with previews ─────────────────────
zstyle ':completion:*' menu no
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors ${(s.:.)LS_COLORS}
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:complete:(cd|__zoxide_z):*' fzf-preview 'eza -1 --color=always --icons=always $realpath 2>/dev/null || ls -1 $realpath'
zstyle ':fzf-tab:complete:(nvim|vim|bat|cat|less):*' fzf-preview 'bat --color=always --line-range=:200 $realpath 2>/dev/null'
[ -f "$ZC/plugins/fzf-tab/fzf-tab.plugin.zsh" ] && source "$ZC/plugins/fzf-tab/fzf-tab.plugin.zsh"

# ── fzf: fd for search, bat/eza for previews ───────────────────────────────
if command -v fd >/dev/null; then
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git'
fi
# Colours come from the terminal's 16-colour palette (Ghostty's Catppuccin
# Latte/Mocha), so fzf follows macOS light/dark without a fixed palette.
export FZF_DEFAULT_OPTS='--height 50% --layout=reverse --border --color=16,info:8,border:8,separator:8,scrollbar:8'

# ── Theme: Catppuccin, picked from the macOS appearance when the shell starts ──
# bat reads BAT_THEME, and delta (git's pager) falls back to it for syntax.
# A shell opened before a light/dark switch keeps its old theme.
if [[ "$(defaults read -g AppleInterfaceStyle 2>/dev/null)" == Dark ]]; then
  export BAT_THEME='Catppuccin Mocha'
else
  export BAT_THEME='Catppuccin Latte'
fi
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:300 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=always {}'"

# ── Tool init (each only if installed) ─────────────────────────────────────
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
command -v direnv >/dev/null && eval "$(direnv hook zsh)"
command -v fzf    >/dev/null && source <(fzf --zsh)
# Atuin takes Ctrl+R; Up arrow is left to history-substring-search below
command -v atuin  >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"

# ── Modern ls / cat ────────────────────────────────────────────────────────
if command -v eza >/dev/null; then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lh --git --icons=auto --group-directories-first'
  alias la='eza -lha --git --icons=auto --group-directories-first'
  alias lt='eza --tree --level=2 --icons=auto --git-ignore'
fi
command -v bat >/dev/null && alias cat='bat --paging=never'

# ── grab <pattern>: ripgrep + fzf with bat preview ─────────────────────────
# ── AWS: granted's `assume` must be sourced to export credentials ──────────
#   assume reveal-prod      credentials for that profile in this shell
#   assume -c reveal-prod   open the AWS console for it (own Chrome profile)
#   assume --unset          clear them (env credentials outrank AWS_PROFILE)
alias assume="source assume"

# ── k9s: read-only whenever it starts against a prod context ───────────────
# Switching to prod with :ctx inside an already-writable session is not covered.
k9s() {
  if [[ "$*" == *prod* || "$(kubectl config current-context 2>/dev/null)" == *prod* ]]; then
    command k9s --readonly "$@"
  else
    command k9s "$@"
  fi
}

unalias grab 2>/dev/null
function grab {
  rg --line-number --no-heading --color=always "$1" | fzf --ansi --delimiter : \
    --preview 'bat --color=always --highlight-line {2} {1}' --preview-window +{2}-/2
}

# ── Syntax highlighting (fast version; falls back to the Homebrew one) ─────
if [ -f "$ZC/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh" ]; then
  source "$ZC/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
else
  source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# ── Up/Down: search history by what you've typed (must load after highlighting)
if [ -f "$ZC/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh" ]; then
  source "$ZC/plugins/zsh-history-substring-search/zsh-history-substring-search.zsh"
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
  bindkey '^[OA' history-substring-search-up
  bindkey '^[OB' history-substring-search-down
fi
