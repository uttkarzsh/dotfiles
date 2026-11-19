# -----------------------------
# Aliases
# -----------------------------

alias python="python3"
alias vlc="/Applications/VLC.app/Contents/MacOS/VLC"
alias gac="git add . && git commit -m"
alias gs="git status"
alias gss="git status --short"
alias gb="git switch"
alias gbc="git switch -c"
alias gl="git log"
alias ai="claude"
alias zshrc="source ~/.zshrc"
alias pls="sudo"

# -----------------------------
# NVM
# -----------------------------

export NVM_DIR="$HOME/.nvm"

[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

# -----------------------------
# Paths
# -----------------------------

export NARGO_HOME="$HOME/.nargo"

export PATH="$PATH:$NARGO_HOME/bin"
export PATH="$PATH:$HOME/.bb"
export PATH="$PATH:$HOME/.aztec/bin"

# -----------------------------
# Compiler Includes
# -----------------------------

export CPLUS_INCLUDE_PATH="/opt/homebrew/Cellar/boost/1.89.0/include:$CPLUS_INCLUDE_PATH"

# -----------------------------
# Prompt
# -----------------------------

autoload -Uz colors && colors
autoload -Uz vcs_info
setopt PROMPT_SUBST

zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '*'
zstyle ':vcs_info:git:*' formats '%F{80}(%b)%m%f'
zstyle ':vcs_info:git+set-message:*' hooks git-dirty

# Adds a single "*" when there are staged or unstaged changes
+vi-git-dirty() {
  if [[ -n ${hook_com[unstaged]} || -n ${hook_com[staged]} ]]; then
    hook_com[misc]='*'
  fi
}

precmd() { vcs_info }

PROMPT='%F{172}%n@%m%f %F{245}in %F{252}%~%f ${vcs_info_msg_0_}
%F{172}❯ %f'

# -----------------------------
# Startup
# -----------------------------

clear
echo ""
fastfetch
echo ""
export PATH="$HOME/.local/bin:$PATH"

export PATH=$PATH:/Users/uttkarsh/.spicetify
export PATH="/opt/homebrew/opt/llvm/bin:$PATH"
eval "$(zoxide init zsh)"

