# Intersect this scope with the live platform and application filters in .chezmoiignore.
deploy() {
  action=$1
  dest={{ .chezmoi.destDir | quote }}
  managed=$(chezmoi managed --include files --exclude encrypted)
  set --
  while IFS= read -r file; do
    case "$file" in
      .zshenv|.zprofile|.zshrc|.zimrc|.tmux.conf|.vimrc|.config/starship.toml|\
      .gitconfig|.gitignore_global|.config/git/allowed_signers|\
      .local-shell-env|.local/bin/vim|\
      .local/bin/git-ssh-sign|.local/bin/terminal-setup|\
      .config/nvim/*|.config/lazygit/*|\
      .config/ghostty/*|.config/alacritty/*|\
      'Library/Application Support/lazygit/'*|'Library/Application Support/com.mitchellh.ghostty/'*)
        set -- "$@" "$dest/$file" ;;
    esac
  done <<FILES
$managed
FILES

  # An empty argument list would operate on the entire home directory.
  if [ "$#" -eq 0 ]; then
    echo 'No terminal files managed by chezmoi.' >&2
    exit 1
  fi
  chezmoi "$action" --parent-dirs --error-on-conflict -- "$@"
  if [ "$action" = apply ] && [ -s "$dest/.zim/zimfw.zsh" ]; then
    exec "$dest/.local/bin/terminal-setup" build
  fi
}
