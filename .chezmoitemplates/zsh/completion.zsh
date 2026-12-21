# Run after Zim has added its completion directory, before registering widgets.
_terminal_compinit() {
  setopt localoptions extendedglob
  local dump="$_terminal_cache/zcompdump-$HOST-$ZSH_VERSION"
  autoload -Uz compinit
  if [[ ! -d $_terminal_cache ]]; then
    compinit -i -D
  elif [[ -n $dump(#qN.m-1) && $dump -nt $ZIM_HOME/init.zsh &&
          -r $dump.path && "$(<"$dump.path")" == "$FPATH" ]]; then
    compinit -C -d "$dump"
  else
    # Refresh the audit daily and after changes to the plugin list or fpath.
    compinit -i -d "$dump.$$" || return
    if [[ -s $dump.$$ ]]; then
      command mv -f "$dump.$$" "$dump"
      _comp_dumpfile=$dump
      # Concurrent panes must not write the same bytecode file.
      zcompile -R "$dump.$$.zwc" "$dump" && command mv -f "$dump.$$.zwc" "$dump.zwc"
      print -r -- "$FPATH" >| "$dump.path"
    fi
  fi

  zstyle ':completion:*' use-cache on
  zstyle ':completion:*' cache-path "$_terminal_cache/completions"
  zstyle ':completion:*' matcher-list 'm:{[:lower:]}={[:upper:]}' '+r:|[._-]=* r:|=*' '+l:|=*'
  zstyle ':completion:*' group-name ''
  zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
  zstyle ':completion:*' menu no
  zstyle ':completion:*' insert-tab false
}

setopt always_to_end complete_in_word no_case_glob no_list_beep
FZF_TMUX=1
FZF_TMUX_OPTS='-p80%'
zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
if (( $+commands[fd] )); then
  export FZF_DEFAULT_COMMAND="${FZF_DEFAULT_COMMAND:-fd --type f --hidden --exclude .git}"
fi
