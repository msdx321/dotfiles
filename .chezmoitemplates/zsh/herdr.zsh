if [[ $HERDR_ENV == 1 || ( -n $REX_BLOCK && -n $REX_SERVER && -z $TMUX ) ]]; then
  # Only select the server for recognized local TUI invocations.
  _codex_use_embedded() {
    [[ -t 0 && -t 1 && ! -v CODEX_EXEC_SERVER_URL ]] || return 1

    while (( $# )); do
      case $1 in
        --) return 0 ;;
        agents|resume|fork) ;;
        --last|--all|--include-non-interactive|--no-alt-screen|--search|--approve-for-me) ;;
        --worktree|--strict-config|--oss) ;;
        -m|--model|-C|--cd|-i|--image|-s|--sandbox|-a|--ask-for-approval|\
        -c|--config|-p|--profile|--add-dir|--enable|--disable|--local-provider)
          (( $# > 1 )) && shift
          ;;
        --(model|cd|image|sandbox|ask-for-approval|config|profile|add-dir|enable|disable|local-provider)=*) ;;
        -*) return 1 ;;
        *)
          # A positional argument can also be a prompt or session ID.
          if [[ $1 == [a-z]* && $1 != *[^a-z0-9-]* ]] && command codex help "$1" >/dev/null 2>&1; then
            return 1
          fi
          ;;
      esac
      shift
    done
    return 0
  }

  codex() {
    local -a args
    # Command Center switches omit CLI overrides. Keep the server scoped to this pane.
    if _codex_use_embedded "$@"; then
      args=(--no-daemon)
    fi

    # Codex's core environment omits the pane identity and session socket.
    local -a keys
    if [[ $HERDR_ENV == 1 ]]; then
      keys=(HERDR_ENV HERDR_SOCKET_PATH HERDR_BIN_PATH HERDR_WORKSPACE_ID HERDR_TAB_ID HERDR_PANE_ID)
    else
      keys=(REX_BLOCK REX_SERVER)
    fi
    local key value
    for key in "${keys[@]}"; do
      value=${(P)key}
      [[ -n $value ]] || continue
      value=${value//\\/\\\\}
      args+=(-c "shell_environment_policy.set.$key=\"${value//\"/\\\"}\"")
    done
    command codex "${args[@]}" "$@"
  }
fi
