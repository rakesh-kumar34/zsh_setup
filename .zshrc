## ─ ZINIT BOOTSTRAP ────────────────────────────────────────────────────────────
source "$HOME/.local/share/zinit/zinit.git/zinit.zsh"

## ─ CORE SHELL & COMPLETION SETUP ─────────────────────────────────────────────
#
export HISTFILE=~/.zsh_history
export HISTSIZE=10000; export SAVEHIST=10000
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS INC_APPEND_HISTORY
setopt AUTO_CD BANG_HIST INTERACTIVE_COMMENTS PROMPT_SUBST
bindkey -e

# --- Standard Zsh Completion System ---
autoload -U compinit && compinit

#
## ─ PLUGIN MANAGEMENT ──────────────────────────────────────────────────────────
#
# --- Prompt ---
zinit ice depth=1; zinit light romkatv/powerlevel10k

# --- Core Interactive Plugins ---
zinit light Aloxaf/fzf-tab
zinit light zsh-users/zsh-autosuggestions
zinit ice lucid wait'0'; zinit light zsh-users/zsh-syntax-highlighting

# --- Utility Plugins & Tools ---
zinit light zsh-users/zsh-completions
zinit light junegunn/fzf
zinit ice from"gh-r" as"program" pick"eza*"; zinit light eza-community/eza

#
## ─ TOOL & ALIAS CONFIGURATION ────────────────────────────────────────────────
#

# --- FZF ---
if command -v rg &>/dev/null; then
  export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git/*"'
  export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
fi
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border' # Simplified, no default preview

# --- Simplified File Content Search (`Ctrl-F`) ---
# Searches for text and shows a simple list of matching FILES.
fzf-grep-widget() {
  # `rg -l` lists files with matches. The fzf result is just the filename.
  local file=$(rg -l --smart-case --no-messages '' | fzf --height 50% --layout=reverse)
  
  # If a file was selected, open it in the default editor.
  if [[ -n "$file" ]]; then
    eval "${EDITOR:-vim} \"$file\""
  fi
  zle reset-prompt
}
zle -N fzf-grep-widget
bindkey '^F' fzf-grep-widget

# --- fzf-tab ---
zstyle ':fzf-tab:complete:cd:*' fzf-preview '' # Disable preview for cd

# --- Aliases & Functions ---
alias zup='zinit self-update && zinit update --all && echo "🌟 Zinit and plugins updated!"'
alias ls='eza'; alias l='eza -l'; alias la='eza -la'; alias ll='eza -l --git -h'; alias lt='eza --tree --level=2'
alias cat='bat --style=numbers --color=always'
alias k='kubectl'
klogs() { local pod=$(kubectl get pods -o name | fzf --height=20% --layout=reverse); [ -n "$pod" ] && kubectl logs -f "$pod"; }

#
## ─ POST-LOAD CONFIG & MANUAL COMPLETIONS ──────────────────────────────────────
#

# --- Zoxide ---
if command -v zoxide &>/dev/null; then eval "$(zoxide init zsh)"; fi

# --- FZF Shell Integration ---
# Manually source the keybindings and completions after ensuring the directory exists.
fzf_plugin_dir="$HOME/.local/share/zinit/plugins/junegunn---fzf"
if [[ -d "$fzf_plugin_dir" ]]; then
  source "$fzf_plugin_dir/shell/key-bindings.zsh"
  source "$fzf_plugin_dir/shell/completion.zsh"
fi

# --- Manual Tool Completion Caching (Robust Method) ---
local comp_cache_dir="${ZDOTDIR:-$HOME}/.cache/zsh/completions"
if [[ ! -d "$comp_cache_dir" ]]; then mkdir -p "$comp_cache_dir"; fi
fpath=($comp_cache_dir $fpath)

# kubectl
if command -v kubectl &>/dev/null; then
  local kubectl_comp_file="$comp_cache_dir/_kubectl"
  if [[ ! -f "$kubectl_comp_file" || "$(command -v kubectl)" -nt "$kubectl_comp_file" ]]; then
    kubectl completion zsh > "$kubectl_comp_file"
  fi
fi

# docker
if command -v docker &>/dev/null; then
  local docker_comp_file="$comp_cache_dir/_docker"
  if [[ ! -f "$docker_comp_file" || "$(command -v docker)" -nt "$docker_comp_file" ]]; then
    docker completion zsh > "$docker_comp_file"
  fi
fi

# aws
if command -v aws_completer &>/dev/null; then complete -C "$(command -v aws_completer)" aws; fi

#
## ─ POWERLEVEL10K INITIALIZATION (MUST BE LAST) ────────────────────────────────
#
[[ -f ~/.p10k.zsh ]] && source ~/.p10k.zsh