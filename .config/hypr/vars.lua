-- 共享变量：主文件与各模块统一从这里取，避免同一个路径/命令散落多处
-- 用法：local v = require("vars")
-- require 路径就是本目录（Hyprland 已把 ~/.config/hypr 加进 package.path）

return {
    mainMod = "SUPER", -- 主修饰键（Windows 键）
    terminal = "kitty",
    fileManager = "thunar",
    -- fuzzel 1.15.0-4 链接 libresvg.so.0.50，但仓库 resvg 已升到 0.51（soname 不匹配）。
    -- 符号实测兼容，用用户目录软链桥接；彻底修复见蓝牙说明同目录的排障记录。
    menu = "env LD_LIBRARY_PATH=/home/keer/.local/lib/fuzzel-compat fuzzel",
    scripts = "~/.config/hypr/scripts",
}
