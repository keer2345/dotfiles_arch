# ─── zsh 配置 ───────────────────────────────────────────────────────
# 结构：oh-my-zsh → 环境/PATH → 工具加载 → 别名 → 函数 → ZLE 钩子
# 备份：~/.zshrc.bak-20261213（2026-12-13 整理前）

# ─── oh-my-zsh ──────────────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"

# 插件：autojump 自带 `j` 别名（下方按需移除）；syntax-highlighting 必须最后加载
plugins=(
  git
  history
  autojump
  sudo
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# ─── autojump ───────────────────────────────────────────────────────
# omz 的 autojump 插件已 source 过；不要再手动 source 一遍。
# 不想要 `j` 简写，用 `autojump` 全名（去掉此行即恢复 `j`）。
unalias j 2>/dev/null

# ─── 环境变量 ────────────────────────────────────────────────────────
# Rust 镜像
export RUSTUP_UPDATE_ROOT=https://mirrors.tuna.tsinghua.edu.cn/rustup/rustup
export RUSTUP_DIST_SERVER=https://mirrors.tuna.tsinghua.edu.cn/rustup

# Go（GOPROXY 保留国内加速；官方源见下行注释）
export GOPATH="$HOME/go"
# export GOPROXY=https://proxy.golang.org,direct
export GOPROXY=https://goproxy.cn,direct

# Maven
export MAVEN_HOME="$HOME/Software/apache-maven-3.9.11"

# uv 缓存放到移动硬盘（盘不在时 uv 会回落到默认缓存，不阻塞）
export UV_CACHE_DIR="/mnt/disk/samsung250g/.cache/uv"

# ─── PATH ───────────────────────────────────────────────────────────
# 一次组装，避免多次 prepend 造成顺序混乱。靠前的优先。
path=(
  "/mnt/disk/samsung250g/GoHome/bin"   # GoHome（外部盘）
  "$HOME/.cargo/bin"                    # Rust
  "$HOME/.local/bin"                    # uv / 本地脚本（原 .local/bin/env 的等价效果）
  "$MAVEN_HOME/bin"                     # mvn
  "$GOPATH/bin"                         # go install 产物
  $path
)
export PATH

# ─── nvm / node ─────────────────────────────────────────────────────
# 不再每次启动 source nvm.sh（约 0.5s）。默认 node 版本直接进 PATH，
# node / npm / npx 立即可用（含 shebang 场景）；nvm 命令本身懒加载。
export NVM_DIR="$HOME/.nvm"
if [[ -d "$NVM_DIR/versions/node" ]]; then
  _node_bin=$(ls -d "$NVM_DIR"/versions/node/*/bin 2>/dev/null | sort -V | tail -1)
  [[ -n "$_node_bin" ]] && path=("$_node_bin" $path) && export PATH
  unset _node_bin
fi

nvm() {
  unfunction nvm 2>/dev/null
  source /usr/share/nvm/init-nvm.sh
  nvm "$@"
}

# ─── thefuck ────────────────────────────────────────────────────────
# 只 eval 一次生成 fk，fuck 作为其别名（原先 eval 了两次，白花约 200ms）。
if (( $+commands[thefuck] )); then
  eval "$(thefuck --alias fk 2>/dev/null)"
  alias fuck='fk'
fi

# ─── ssh-agent ──────────────────────────────────────────────────────
# 只读 keychain 导出的环境文件：纯文件读取，0 进程、不抢 state 锁。
# 绝不要在启动时调 `keychain add` 或旧式 `keychain --eval <key>`：它会在终端里
# 停下等 "Press Enter to run ssh-add"，随后再问私钥口令 —— 配合 2>/dev/null
# 就是静默死等，而且它持着 state 锁，会让之后所有 keychain 调用一起卡住。
# 需要把私钥装进 agent 时，手动执行一次：keychain add ~/.ssh/id_ed25519
if [[ -t 0 ]] && (( $+commands[keychain] )); then
  for _kc_env in "$HOME"/.keychain/*-sh(Nom[1]); do
    source "$_kc_env"
  done
  unset _kc_env
  # 兜底：没有环境文件或 socket 已失效时才起 agent（只起 agent，不加载私钥）。
  # -k 1：keychain 不退时 1 秒后 SIGKILL，避免又被 state 锁拖住。
  if [[ -z "$SSH_AUTH_SOCK" || ! -S "$SSH_AUTH_SOCK" ]]; then
    _kc_eval=$(timeout -k 1 3 keychain agent start --eval 2>/dev/null)
    [[ -n "$_kc_eval" ]] && eval "$_kc_eval"
    unset _kc_eval
  fi
fi

# ─── 别名：常用 ─────────────────────────────────────────────────────
alias vim='nvim'
alias r='ranger'
alias kclock='tty-clock -c -C 2 -s -f -B -D'
alias idea='$HOME/Software/JetBrains/IDEA/bin/idea.sh > $HOME/Software/JetBrains/IDEA/output.log 2>&1'

# 递归 grep，自动跳过常见大目录
alias ngrep='grep -r --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=.git --exclude-dir=.venv --exclude-dir=__pycache__'

# 代理开关
alias eproxy='export http_proxy=http://127.0.0.1:7890 https_proxy=http://127.0.0.1:7890'
alias dproxy='unset http_proxy https_proxy'

# 注意：覆盖了真实的 `fdisk` 命令（分区操作会被吞成只读列表）。
# 需要真正分区时用 `command fdisk` 或 /sbin/fdisk。
alias fdisk='sudo fdisk -l'

# ─── 别名：SSH ──────────────────────────────────────────────────────
alias ssh_aliyun='ssh keer@120.78.231.219'
alias ssh_tencent='ssh keer@175.178.230.127'

# ─── 别名：外接硬盘 ─────────────────────────────────────────────────
# 不要写死 /dev/sdX：插拔顺序或换盘后设备名会变（sda1 就从三星变成过东芝）。
# 设备识别交给 /etc/fstab 里的 UUID，这里一律按「挂载点」操作，由 fstab 反查设备。
# 前提：fstab 有对应条目且带 user 选项，普通用户才能免 sudo 挂载。
# 挂载：先试普通用户，失败回退 sudo。
# 免 sudo 是否能成，取决于 fstab 用哪个驱动：
#   ntfs3（内核驱动）→ setuid 的 mount(8) 替你开设备，普通用户可挂；
#   ntfs-3g（外部 FUSE）→ 它自己不是 setuid，打不开块设备，非 root 一定失败
#     （报 "Unprivileged user can not mount NTFS block devices using the external FUSE library"）。
_m() {
  mount "$1" && return 0
  print -u2 "普通用户挂载失败，改用 sudo（可能需要输密码）"
  sudo mount "$1"
}
m-toshiba() { _m /mnt/disk/toshiba500g }
m-samsung() { _m /mnt/disk/samsung250g }
m-wd()      { _m /mnt/disk/westdata2t }

# 卸载：先按普通用户试，失败再回退 sudo。
# 免 sudo 的前提有两个（缺一就要密码）：
#   1) fstab 该行有 user 选项 —— 已有；
#   2) 这块盘是「你自己」挂的。root 挂的 FUSE 盘在 mountinfo 里是 user_id=0，
#      内核只允许挂载属主卸载，umount 的 setuid 也救不了。
_um() {
  umount "$1" && return 0
  print -u2 "普通用户卸载失败，改用 sudo（可能需要输密码）"
  sudo umount "$1"
}
um-toshiba() { _um /mnt/disk/toshiba500g }
um-samsung() { _um /mnt/disk/samsung250g }
um-wd()      { _um /mnt/disk/westdata2t }

# 列块设备 + UUID + 挂载点，插拔后排查用（替代原来 grep sda 的写法）
alias disks='lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,UUID,MOUNTPOINT'

# ─── 别名：Python / uv ──────────────────────────────────────────────
alias ruffall='uv run ruff check --fix && uv run ruff format'

# ─── 函数 ───────────────────────────────────────────────────────────
# 用 uv 环境给当前目录注册 Jupyter kernel
uv-kernel-install() {
  local name="${1:-$(basename "$PWD")}"
  uv run ipython kernel install --user \
    --name="$name" \
    --display-name "$name (uv)"
}

# ─── Ctrl+Shift+V 智能粘贴 ──────────────────────────────────────────
# kitty 保持原生粘贴，文本在 zsh / nvim / ssh 里都正常。
# 这里只挂 bracketed-paste 钩子：粘进来若全是 file:// URI，就把文件复制到
# 当前目录；否则原样插入（多行不会被当回车执行）。
smart-bracketed-paste() {
  local pasted line only_uris=1 names at
  zle .bracketed-paste pasted
  [[ -n "$pasted" ]] || return

  # 兼容 CRLF 与 gnome-copied-files 的 copy/cut 首行
  for line in ${(f)pasted}; do
    line=${line%$'\r'}
    [[ -z "$line" || "$line" == copy || "$line" == cut ]] && continue
    [[ "$line" == file://* ]] || { only_uris=0; break }
  done

  if (( only_uris )) && names=$(pastefiles 2>/dev/null) && [[ -n "$names" ]]; then
    zle -M "已粘贴文件到 $PWD: ${(j:, :)${(f)names}}"
    zle reset-prompt
    return
  fi

  at=$CURSOR
  BUFFER="${BUFFER[1,at]}$pasted${BUFFER[at+1,-1]}"
  CURSOR=$(( at + ${#pasted} ))
}
zle -N bracketed-paste smart-bracketed-paste
