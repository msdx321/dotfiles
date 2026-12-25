# dotfiles

用 chezmoi 管理配置。Zsh 和 tmux 的源码按功能拆分，部署时分别合成 `~/.zshrc` 和 `~/.tmux.conf`，启动时无需遍历目录。

## 日常修改

用 `chezmoi cd` 进入仓库，修改下表中的源文件，再运行 `terminal-setup diff` 预览和 `terminal-setup apply` 应用。已有 Zim 时，应用后会离线重建缓存。新开终端即可加载 Zsh 配置，已有 tmux 会话用前缀键加 `r` 重载。

| 修改内容 | 源文件 |
| --- | --- |
| 环境变量、登录、交互启动顺序 | `dot_zshenv.tmpl`、`dot_zprofile.tmpl`、`dot_zshrc.tmpl` |
| 补全、zoxide、命令别名、Rex | `.chezmoitemplates/zsh/` |
| Zim 模块和加载顺序 | `dot_zimrc.tmpl` |
| tmux 基础设置、快捷键和会话恢复 | `dot_tmux.conf.tmpl` |
| tmux 剪贴板、状态栏 | `.chezmoitemplates/tmux/` |
| Git、SSH 签名、Vim、Neovim | `dot_gitconfig.tmpl`、`private_dot_local/bin/executable_git-ssh-sign.tmpl`、`dot_vimrc.tmpl`、`private_dot_config/nvim/` |
| Windows 的 PowerShell 7 和 git 别名 | `private_Documents/PowerShell/`、`.chezmoiexternal.toml` |
| 平台判断和文件范围 | `.chezmoi.toml.tmpl`、`.chezmoiignore` |
| 系统包、Zim 和 tmux 插件版本 | `.chezmoidata/packages.yaml`、`.chezmoidata/plugins.yaml` |
| 共享家目录机器的环境变量、Vim 包装和引导文件 | `dot_local-shell-env.tmpl`、`private_dot_local/bin/executable_vim.tmpl`、`.chezmoiscripts/` |
| 共享家目录机器的开发工具版本和安装 | `.chezmoidata/tools.yaml`、`.chezmoitemplates/setup/tools.sh.tmpl` |
| 运行 Rex server 的主机和安装脚本 | `.chezmoidata/rex.yaml`、`.chezmoiscripts/` |
| 部署命令和终端文件清单 | `private_dot_local/bin/executable_terminal-setup.tmpl`、`.chezmoitemplates/setup/` |

`terminal-setup` 只处理 [deploy.sh](../.chezmoitemplates/setup/deploy.sh) 列出的终端、编辑器和 Git 文件，跳过 SSH 路由和密钥、Codex、VS Code 及加密文件。要同步整套配置，先用 `chezmoi diff` 检查，再运行 `chezmoi apply`。部分个人配置需要 age 密钥。

## 首次部署

macOS 和 Linux 先准备 Git 和 chezmoi。已有仓库可跳过第一行。

```sh
chezmoi init msdx321
chezmoi apply --parent-dirs ~/.local/bin/terminal-setup
setup="$HOME/.local/bin/terminal-setup"
```

仅个人 macOS 和 Arch 设备可选用 `"$setup" packages` 安装系统包，包含 Neovim 和 lazygit。macOS 需要 Homebrew。其他个人 Linux 设备自行准备所需工具。非个人设备使用精简配置，运行 `install` 时会补齐常用终端工具。

Windows 直接使用 chezmoi，不部署此脚本。先用 winget 安装 chezmoi、Starship、zoxide、fzf、fd、bat、eza 和 lazygit，再运行 `Install-PSResource PSFzf`。

先准备工具，再应用配置。chezmoi 会根据当前 PATH 决定编辑器和部分应用的配置。

```sh
"$setup" diff
"$setup" apply
"$setup" install
```

- `install` 需要 Zsh、Git 和 curl，按需下载 Zim 和 tmux 插件。新增 Zim 模块后再运行一次。
- 精简配置的 `install` 优先用系统包管理器安装缺少的 Starship、eza、bat、fd、ripgrep、fzf 和 zoxide。无法免密安装、缺包或 fzf 不支持 `--zsh` 时，会将对应工具装到 `~/.local/bin`。macOS 上若无法通过 Homebrew 安装 eza，需要用 Cargo 编译。
- `build` 只离线重建 Zim 和工具缓存。升级 fzf、zoxide 或 Starship 后可单独运行。
- `editor` 用于已装 Neovim 的 macOS 和 Linux 设备。先检查 `lazy-lock.json`，插件版本一致时直接返回。

设备身份和桌面标志在初始化时写入本机配置。需要调整时，用 `chezmoi edit-config` 修改 `[data]` 下的 `isPersonalDevice` 或 `hasDesktop`，然后重新部署 `terminal-setup` 并预览差异。

## 共享家目录的远程机器

malizia、tock 这类机器的家目录在 NFS 上，配置和工具放在各自的 `/local/$USER/home`。首次部署在目标机器上运行：

```sh
umask 077
root=/local/$USER/home
mkdir -p "$root"
export XDG_CONFIG_HOME="$root/.config" XDG_DATA_HOME="$root/.local/share" XDG_CACHE_HOME="$root/.cache"
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "$root/.local/bin" init --apply --destination "$root" msdx321
. "$root/.local-shell-env"
terminal-setup install
```

之后用 `chezmoi update` 更新。apply 时会让家目录里的 `.profile`、`.bashrc`、`.bash_profile`、`.zshenv` 和 `.tmux.conf` 指向本机目录，内容不同的旧文件备份到 `$root/.state/backups`。`~/.vscode-server` 也会链接到 `$root/.vscode-server`。

`install` 还会把 Neovim、nvm 和 Node、Rust、tree-sitter 装到 `$root/.local`。所有命令都在 `.local/bin`，需要附属文件的工具本体放在 `.local/tools`。编译 tree-sitter 需要 C 编译器。升级时修改 `.chezmoidata/tools.yaml`，更新后再运行 `terminal-setup install`。Rust 用 `rustup update` 升级。最后会应用 Neovim 配置，并按 `lazy-lock.json` 安装插件。

## Rex server

[rex.yaml](../.chezmoidata/rex.yaml) 列出的 Linux 主机在 `chezmoi apply` 时会用官方脚本把 Rex 装到当前用户下，并在开机时启用 `rex.socket`。Mac 通过 SSH 连接，主机写在 `private_dot_config/rex/init.lua`。

Rex 不会自动更新。需要时在对应机器上重跑官方命令：

```sh
curl -fsSL https://pkgs.superlogical.com/rex/install.sh | sh -s -- --user
```

运行中的 server 会继续用旧版。`rex server stop` 会结束其中运行的程序，下次连接时启动新版并恢复会话。

卸载时先从 `rex.yaml` 删除主机名，再在该机器上运行 `rex server uninstall`。共享家目录的机器把二进制、状态和 systemd 用户 unit 都链接到本机目录，互不影响。
