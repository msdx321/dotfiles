if (( $+commands[zoxide] )); then
  if [[ $_terminal_cache/zoxide.zsh -nt $commands[zoxide] ]]; then
    source "$_terminal_cache/zoxide.zsh"
  else
    eval "$(zoxide init zsh --hook pwd)"
  fi
  alias j=zi zz=zi

  # Try history before zoxide's local completion for `z <Tab>` and `z word<Tab>`.
  _terminal_z_history() {
    (( CURRENT == 2 && $#words == 2 && _matcher_num == 1 )) || return 1
    [[ -z $SUFFIX && $PREFIX != */* && $PREFIX != [~.-]* ]] || return 1

    local -a dirs
    dirs=(${(f)"$(command zoxide query --list --exclude "$PWD" -- "${(Q)PREFIX}")"})
    (( $#dirs )) || return 1

    _compskip=all
    # Show choices immediately even when all paths share a prefix.
    compstate[insert]=menu
    compadd -U -V directories -S / -d dirs -a dirs
  }
  compdef -p _terminal_z_history z
  zstyle ':completion:*:z:*' sort false
  zstyle ':fzf-tab:complete:z:*' query-string input
  zstyle ':fzf-tab:complete:z:*' fzf-flags --no-sort --no-multi
fi
