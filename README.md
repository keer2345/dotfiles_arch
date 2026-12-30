# dotfiles for Archlinux 
## Archlinux
- [我的 Archlinux 笔记](https://github.com/keer2345/reading-notes/tree/main/it/linux/archlinux)

## 如何同步 dotfiles

- [yadm](https://github.com/yadm-dev/yadm)
- [Yadm Getting Started](https://yadm.io/docs/getting_started#)

```sh
yadm init
yadm add .zshrc
yadm commit -a

yadm remote add origin <url>
yadm push -u origin <local branch>:<remote branch>

yadm pull
yadm status
```

## Window Manager

- [Hyprland](https://hypr.land)
- [Openbox](.config/openbox/README.md)
- [bspwm](.config/bspwm/README.md)

## 中文输入法
采用 **fcitx5 + rime**
- 雾凇拼音 `rime-ice-pinyin-git` (可选 `rime-ice`，其还包含了双拼)
- 五笔 `rime-wubi` (可选 `oh-my-rime-wubi86_jidian-git`、`oh-my-rime-wubi98_mint-git`)

## 其它
- [vsftpd搭建](./.yadm_doc/vsftpd.md)
