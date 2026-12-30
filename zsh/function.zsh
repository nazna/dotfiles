export FZF_DEFAULT_OPTS='
  --ansi
  --cycle
  --layout=reverse
  --info=inline
  --bind=tab:down,shift-tab:up'

function fzf_history() {
  BUFFER=$(history -n -r 1 | fzf -e +s +m --query="$LBUFFER" --prompt="history > ")
  CURSOR=$#BUFFER

  zle reset-prompt
}

zle -N fzf_history
bindkey '^r' fzf_history

function fzf_ghq() {
  local repository=$(ghq list | fzf +m --query="$LBUFFER" --prompt="ghq > ")

  if [[ -n "$repository" ]]; then
    BUFFER="cd $(ghq root)/${repository}"
    zle accept-line
  fi

  zle reset-prompt
}

zle -N fzf_ghq
bindkey '^g' fzf_ghq

function fzf_switch() {
  local branch=$(git for-each-ref --format='%(refname:short)' refs/heads refs/remotes | sed 's/origin\///' | awk '!a[$1]++' | grep -x -v 'HEAD' | grep -x -v $(git symbolic-ref --short HEAD) | fzf +m --query="$LBUFFER" --prompt="switch > ")

  if [[ -n "$branch" ]]; then
    BUFFER="git switch ${branch}"
    zle accept-line
  fi

  zle reset-prompt
}

zle -N fzf_switch
bindkey '^b' fzf_switch

function gcma() {
  local diff=$(git diff --staged)

  if [[ -z "${diff}" ]]; then
    echo "No changes staged."
    return 1
  fi

  local prompt='Generate a one-line imperative commit message (<60 chars) summarizing the diff without changes. Start with lowercase, no period, no prefixes, no body, no explanation, no backticks. Output ONLY the message.'
  local msg=$(ori pi --model deepseek/deepseek-v4.1-flash --reasoning-effort none -- --no-session --print "${prompt}" <<< "${diff}")

  if [[ -z "${msg}" ]]; then
    echo "No message generated."
    return 1
  fi

  print -z "git commit -m \"${msg}\""
}

function tldraw() {
  local win_local linux_local

  win_local=$(cd /mnt/c && cmd.exe /c "echo %LOCALAPPDATA%" 2>/dev/null | tr -d '\r') || return 1
  linux_local=$(wslpath -u "$win_local") || return 1

  local exe="${linux_local}/Programs/tldraw office/tldraw office.exe"
  
  if [ $# -eq 0 ]; then
    nohup "$exe" >/dev/null 2>&1 &
  else
    nohup "$exe" "$(wslpath -w "$1")" >/dev/null 2>&1 &
  fi
}
