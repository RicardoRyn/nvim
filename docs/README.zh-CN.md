# 我的 Neovim 配置

[English](../README.md) | 简体中文

> [!IMPORTANT]
> 这不是 Neovim 发行版，而是我个人在用的配置，分享出来供大家参考。
>
> 需要 Neovim 0.13 或更高版本。本配置使用内置插件管理器 `vim.pack`、
> 它的原生 Ex 命令，以及消息界面 `vim._core.ui2`。

![nvim](assets/nvim.png)

## 特性

### 插件管理

插件由 `vim.pack` 管理；插件列表位于 `lua/config/pack.lua`。

已安装但不再被本配置声明的插件会被视为孤儿插件，
并在下次启动 Neovim 时自动删除。

如果想停用某个插件但保留已安装的文件，可以将它移到 `disabled_specs`。
其中的插件不会加载，也不会被当作孤儿插件清理。

| 命令                              | 快捷键       | 说明                         |
| --------------------------------- | ------------ | ---------------------------- |
| `:packupdate ++offline [name...]` | `<leader>Ps` | 离线查看已有更新，不拉取     |
| `:packupdate [name...]`           | `<leader>Pu` | 拉取更新，应用前先审查       |
| `:packupdate! [name...]`          | `<leader>PU` | 跳过确认，直接应用更新       |
| `:packdel <name...>`              | 无           | 删除指定的未激活插件         |

### 启动

已启用 `vim.loader`，编译后的 Lua 模块会被缓存，后续启动更快。

补全由 `mini.completion` 和 `mini.snippets` 提供，在打开第一个普通文件缓冲区时
才初始化，见 `plugin/mini_completion.lua`。`lua/utils/snippets.lua` 按语言加载
`snippets/` 中的代码片段，并启动提供片段补全的 LSP 服务器。

`:StartupTime` 本身不做任何测量。它读取 `nvim --startuptime <log_file>`
写出的日志，并报告最后一条 `--- NVIM STARTED ---` 行上的耗时。
所以你必须用 `--startuptime` 启动 Neovim，
或通过 `NVIM_STARTUP_LOG` 指向该日志路径。

每次手动敲 `nvim --startuptime <log_file>` 太繁琐，可以在 `.bashrc` 里
包装 `nvim` 命令，让每次启动都自动传入日志并在退出时删除：

```bash
function nvim() {
  local dir="${TMPDIR:-/tmp}"
  dir="${dir%/}"
  local log="$dir/nvim-startup-$$.log"
  NVIM_STARTUP_LOG="$log" command nvim --startuptime "$log" "$@"
  local rc=$?
  rm -f "$log"
  return $rc
}
```

> 你完全可以忽略启动耗时，甚至永远不用 `:StartupTime`。
> 至少在我的日常使用中，这套配置启动得足够快。

### Treesitter

本配置使用 [`nvim-treesitter`](https://github.com/nvim-treesitter/nvim-treesitter)
管理 Tree-sitter 解析器及其查询文件，为 Neovim 提供基于语法树的编辑特性。
安装解析器需要 [tree-sitter-cli](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md)
来构建。请确保该 CLI 已安装并在你的 `PATH` 中。

如果你使用 cargo：

```bash
cargo install --locked tree-sitter-cli # 从源码构建
# 或
cargo binstall tree-sitter-cli # 使用 cargo-binstall
```

### LSP

`lsp/` 内置了六个预配置的语言服务器，通过 `lua/config/lsp.lua` 中的
`vim.lsp.enable()` 启用：

- `lua_ls`
- `pyright`
- `bashls`
- `marksman`
- `rust_analyzer`
- `texlab`

> 服务器配置来自 [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)，
> 而服务器本身由 [mason.nvim](https://github.com/mason-org/mason.nvim)
> 安装和管理。
>
> 编辑 `plugin/mason_nvim.lua` 中的安装列表，即可去掉不需要的服务器
> 或添加其他服务器。

### 自定义模块

有些小功能不必单独装插件，由下面这些自定义模块实现：

| 模块             | 说明                                                                                       |
| ---------------- | ------------------------------------------------------------------------------------------ |
| `sessions`       | 按工作目录保存和恢复会话（见 `plugin/sessions.lua`）                                       |
| `buffer_actions` | 循环切换、移动、关闭和固定缓冲区；供 heirline 标签栏使用（见 `lua/utils/buffer_actions`）  |
| `csv_view`       | CSV 渲染、固定表头、大文件采样列宽（见 `lua/utils/csv_view`）                              |
| `heirline`       | 状态栏（15+ 组件）与标签栏（bufferline / tabpages）构建块（`lua/utils/heirline`）          |
| `lazy`           | 只在首次按下映射键或执行命令时才运行插件初始化（见 `lua/utils/lazy`）                      |
| `mini_nvim`      | 部分 `mini.nvim` 插件的扩展：`mini.files` 辅助功能与 clue 集成（见 `lua/utils/mini_nvim`） |
| `snacks_nvim`    | `snacks.nvim` 的配置与扩展：选择器、缩进、todo、图片、调试工具（见 `lua/utils/snacks_nvim`） |
| `icons.lua`      | 图标字形映射（diff、诊断、DAP 等）（见 `lua/utils/icons.lua`）                             |
| `jj_log`         | 显示在 heirline 状态栏中的 `jj log` 信息（见 `lua/utils/jj_log.lua`）                      |
| `copy_reference` | 复制 `@path` 引用到剪贴板：普通模式下为整个文件，可视选区为 `@path :Lx:Cy-...`（见 `lua/utils/copy_reference.lua`） |
| `snippets`       | `mini.snippets` 加载器：来自 `snippets/` 的语言片段 + LSP 片段服务器（见 `lua/utils/snippets.lua`） |
| `special_mode`   | 检测特殊启动上下文，例如 jj 或 hunk.nvim 的 diff 编辑器（见 `lua/utils/special_mode.lua`） |
| `system`         | 系统检测（Windows / macOS / Linux 及具体发行版）（见 `lua/utils/system.lua`）              |

> `lua/utils/deprecations/` 存放旧配置。
> 这些文件永远不会被加载，仅作为备份和参考保留。
> 不需要的话可以直接删除该目录。

#### 本地开发插件

`lua/dev/` 直接加载本地插件仓库，不通过 `vim.pack` 安装：macOS/Linux 使用
`~/repositories/nvim_dev/`，Windows 使用 `E:/git_repositories/nvim_dev/`。
没有对应仓库时会弹出警告通知（不会自动安装）；加载出错由 `mini.misc.safely()`
捕获并以警告展示，不会中断启动。

- **jj-squash-hunk.nvim** — 用 `<leader>gs` 或 `:JJSquashHunk` 将光标下的
  改动块（hunk），或与可视选区重叠的所有改动块，合并到父变更 `@-`。
- **rex-navigator.nvim** — `Ctrl-h/j/k/l` 先在 Neovim 分屏间导航，到达边缘后
  切换到 Rex 面板。映射仅在 Rex 会话（`REX_BLOCK`）内激活，
  且必须同时安装 Rex 端的配套模块（见该插件的 README）。

### VSCode 集成

本配置通过 [VSCode Neovim](https://github.com/vscode-neovim/vscode-neovim)
支持在 VSCode 中进行模式化编辑。

> 我平时需要编辑 Jupyter Notebook，而 Neovim 对它的支持比较有限。
> 所以我用 VSCode 编辑 Notebook，再通过这个扩展保留熟悉的 Neovim 操作方式，
> 用起来效果不错。

#### 设置

1. **从 VSCode 市场安装 `VSCode Neovim` 扩展**。

2. **在 VSCode 设置（`settings.json`）中配置该扩展**：

   ```json
   {
     // vscode-neovim
     "vscode-neovim.neovimClean": false,
     "extensions.experimental.affinity": {
       "asvetliakov.vscode-neovim": 1
     },
     "vscode-neovim.compositeKeys": {
       "jk": {
         "command": "vscode-neovim.escape"
       }
     }
   }
   ```

3. 为了获得更好的体验，还需要在 VSCode 的 `keybindings.json` 中配置一些快捷键。
   参考我的[设置](docs/Code/keybindings.json)。

#### VSCode 中可用的插件

`vim.pack` 在两种环境中添加相同的插件声明。大多数插件配置脚本在
`vim.g.vscode` 被设置时会跳过初始化，把 UI 和终端留给 VSCode。
以下编辑类插件会在 VSCode 中配置：

- **flash.nvim** - 快速光标跳转
- **mini.ai** - 增强文本对象，编辑更智能
- **mini.bracketed** - 用 `[` / `]` 跳转到上一个/下一个目标
- **mini.misc** - 辅助工具（`safely` 延迟/懒加载初始化）
- **mini.move** - 向任意方向移动选区和行
- **mini.operators** - 排序、替换、复制、求值文本
- **mini.pairs** - 自动闭合括号和引号
- **mini.splitjoin** - 代码拆分与合并
- **mini.surround** - 快速包围操作（添加/删除/修改）
- **nvim-spider** - 子词感知的 `w`/`e`/`b`/`ge` 移动
- **nvim-treesitter-textobjects** - 基于 Treesitter 的文本对象

VSCode 专属的主要快捷键见下方的 [VSCode 快捷键](#vscode-快捷键)。

## 项目结构

<details>
<summary> 点击展开 </summary>

```text
~/.config/nvim/
├── init.lua                  # 入口
├── nvim-pack-lock.json       # 插件版本锁文件
├── stylua.toml               # Lua 格式化配置
├── .luarc.json               # Lua LSP 配置
├── .github/                  # CI 工作流
│
├── lua/
│   ├── config/               # 核心配置
│   │   ├── autocmds.lua      # 自动命令
│   │   ├── keymaps.lua       # 键位映射
│   │   ├── lsp.lua           # LSP 服务器启用 + LspAttach 键位
│   │   ├── options.lua       # Neovim 选项
│   │   └── pack.lua          # vim.pack 插件声明
│   │
│   ├── dev/                  # 本地开发插件（jj-squash-hunk、rex-navigator）
│   ├── neogen/               # Neogen 注释模板
│   │   └── python/           # Python 文档字符串模板
│   └── utils/                # 工具模块
│       ├── buffer_actions/   # 缓冲区管理
│       ├── csv_view/         # CSV 查看器（列对齐、固定表头、大文件）
│       ├── deprecations/     # 归档配置（不加载）
│       ├── heirline/         # Heirline 状态栏/标签栏组件
│       ├── lazy/             # 延迟插件初始化，直到按键或命令被使用
│       ├── mini_nvim/        # mini.files 辅助功能与 clue 集成
│       ├── snacks_nvim/      # Snacks.nvim 配置
│       ├── copy_reference.lua # 复制文件/选区引用到剪贴板
│       ├── icons.lua         # 图标映射
│       ├── jj_log.lua        # JJ log 辅助函数
│       ├── snippets.lua      # mini.snippets 加载器（语言片段 + LSP 服务器）
│       ├── special_mode.lua  # 特殊模式检测（如 jj desc、hunk.nvim 的 jj split）
│       └── system.lua        # 系统检测（Windows/Mac/Linux）
│
├── plugin/                   # 各插件配置 + 自定义脚本
│   ├── mini_completion.lua   # 延迟的 mini.completion + mini.snippets 初始化
│   ├── sessions.lua          # 会话管理器（自定义）
│   └── ...（每个插件一个文件）
│
├── docs/                     # 截图资源 + VSCode 快捷键参考
├── ftplugin/                 # 文件类型设置（简单）
├── after/                    # 文件类型设置 & treesitter 查询覆盖
├── lsp/                      # LSP 服务器定义（nvim-lspconfig 默认值）
└── snippets/                 # 自定义代码片段
```

</details>

## 快捷键

Leader 键是 `<Space>`，local leader 键是 `\`。

### Leader 快捷键

<details>
<summary> 点击展开 </summary>

```text
<leader>
├── <Space> -- 查找文件
├── a (AI)
│   ├── a - Sidekick 开关
│   ├── d - Sidekick 关闭会话
│   ├── f - Sidekick 发送文件
│   ├── p - Sidekick 提示词
│   ├── s - Sidekick 选择工具
│   ├── t - Sidekick 发送当前对象
│   └── v - Sidekick 发送可视选区
├── b (缓冲区)
│   ├── a - 关闭所有缓冲区
│   ├── b - 挑选并关闭缓冲区
│   ├── d - 关闭缓冲区
│   ├── l - 关闭左侧缓冲区
│   ├── o - 关闭其他缓冲区
│   ├── p - 固定/取消固定缓冲区
│   ├── r - 关闭右侧缓冲区
│   ├── < - 缓冲区左移
│   └── > - 缓冲区右移
├── d (调试 / DAP)
│   ├── b - 断点开关
│   ├── B - 条件断点
│   ├── c - 运行到光标
│   ├── C - 清除所有断点
│   ├── d - 断开连接（终止被调试进程）
│   ├── D - 断开连接（保留被调试进程运行）
│   ├── h - 悬停查看变量
│   ├── i - 单步进入
│   ├── k - 单步跳出（同 <leader>dO）
│   ├── l - 启动 OSV 调试服务器
│   ├── o - 单步跳过
│   ├── O - 单步跳出
│   ├── r - 重启调试
│   ├── R - REPL 开关
│   ├── s - 启动/继续
│   ├── t - 终止会话
│   ├── u - 调试 UI 开关
│   ├── v - 虚拟文本开关
│   └── f (浮窗)
│       ├── e - 浮窗查看表达式
│       ├── f - 浮窗查看调用栈
│       ├── s - 浮窗查看会话
│       ├── S - 浮窗查看作用域
│       └── t - 浮窗查看线程
├── D (开发)
│   ├── m - Snacks 性能指标
│   ├── r - Snacks 运行 Lua
│   └── s - Snacks 内存大小
├── e (文件浏览)
│   ├── e - 文件管理（mini.files）
│   └── f - 打开当前文件所在目录
├── f (查找)
│   ├── c - 查找配置文件
│   ├── g - 查找 git 文件
│   ├── s - 智能查找（最近 + 模糊）
│   ├── p - 查找项目
│   ├── r - 查找最近文件
│   ├── t - 查找所有 todo（当前文件）
│   └── T - 查找核心 todo（当前文件）
├── g (Git)
│   ├── b - 行 blame
│   ├── p - 预览 hunk（内联）
│   ├── P - 预览 hunk（浮窗）
│   ├── r - 重置 hunk
│   ├── R - 重置缓冲区
│   ├── s - 将 hunk / 选区 squash 进 @-（本地开发插件）
│   ├── t - 行 blame 开关
│   ├── w - 单词级 diff 开关
│   └── h (GitHub)
│       ├── i - GitHub Issues（打开的）
│       ├── I - GitHub Issues（全部）
│       ├── p - GitHub Pull Requests（打开的）
│       └── P - GitHub Pull Requests（全部）
├── j (Jujutsu)
│   ├── a - 查看逐行修改记录（jj annotate）
│   ├── A - 丢弃变更（jj abandon）
│   ├── b (书签)
│   │   ├── c - JJ 创建书签
│   │   ├── d - JJ 删除书签
│   │   └── m - JJ 移动书签
│   ├── B - JJ 在浏览器中打开
│   ├── d - JJ 对比当前缓冲区
│   ├── D - 编辑变更描述（jj describe）
│   ├── e - 切换到指定变更进行编辑（jj edit）
│   ├── f - 获取远端更新（jj fetch）
│   ├── l - 查看全部变更日志
│   ├── L - 查看变更日志
│   ├── n - 新建变更（jj new）
│   ├── N - 在当前变更前插入新变更
│   ├── r - 变基（jj rebase）
│   ├── R - 重做（jj redo）
│   ├── s - 查看工作区状态（jj status）
│   ├── S - 合并变更（jj squash）
│   ├── U - 撤销（jj undo）
│   ├── p (推送 / PR)
│   │   ├── l - JJ 打开 PR（列出可用书签）
│   │   ├── p - 推送到远端（jj push）
│   │   └── r - JJ 从当前修订或父修订的书签打开 PR
│   └── t (标签)
│       ├── d - JJ 删除标签
│       ├── p - JJ 推送标签
│       └── s - JJ 设置标签
├── l (LSP)
│   ├── a - LSP 代码操作
│   ├── d - LSP 诊断（浮窗）
│   ├── f - 格式化缓冲区或选区（conform.nvim）
│   ├── i - LSP 实现
│   ├── m - 拆分/合并开关（mini.splitjoin）
│   ├── n - LSP 重命名
│   ├── N - 生成文档字符串
│   ├── r - LSP 引用
│   ├── R - LSP 重启
│   ├── t - LSP 类型定义
│   ├── v - 虚拟环境（仅 Python）
│   └── x - LSP codelens
├── n (通知)
│   ├── m - 消息历史
│   └── n - 通知历史
├── o - 大纲
├── P (Pack)
│   ├── s - 插件状态
│   ├── u - 插件更新
│   └── U - 插件更新（免确认）
├── s (搜索)
│   ├── b - 搜索缓冲区
│   ├── c - 搜索命令
│   ├── d - 搜索诊断（当前缓冲区）
│   ├── D - 搜索诊断（全部）
│   ├── h - 搜索帮助文档
│   ├── H - 搜索高亮组
│   ├── i - 搜索图标
│   ├── I - 搜索传入调用
│   ├── j - 搜索 jj 变更文件
│   ├── J - 搜索跳转历史
│   ├── k - 搜索键位映射
│   ├── l - 搜索 LSP 信息
│   ├── L - 搜索位置列表（loclist）
│   ├── m - 搜索标记
│   ├── M - 搜索 man 手册
│   ├── O - 搜索传出调用
│   ├── p - 搜索拼写建议
│   ├── P - 搜索选择器
│   ├── r - 恢复上次搜索
│   ├── s - 搜索 LSP 符号
│   ├── S - 搜索工作区 LSP 符号
│   ├── t - 搜索所有 todo
│   ├── T - 搜索核心 todo
│   ├── u - 搜索撤销树
│   ├── v - 搜索剪贴板历史
│   ├── x - 搜索 quickfix 列表
│   ├── " - 搜索寄存器
│   ├── . - 搜索临时缓冲区
│   ├── / - 搜索历史
│   └── : - 命令历史
├── t (标签页/终端)
│   ├── d - 关闭标签页
│   ├── f - 浮动终端
│   ├── n - 新建标签页
│   ├── r - 重命名标签页
│   ├── s - 标签页分屏
│   ├── t - 底部终端
│   ├── v - 侧边终端
│   └── z - 标签页 zoxide（tcd）
├── u (UI)
│   ├── a - 动画开关
│   ├── b - 明暗背景切换
│   ├── c - 选择配色方案
│   ├── d - 诊断开关
│   ├── D - 聚焦变暗开关
│   ├── h - 内联提示开关
│   ├── i - 缩进指示开关
│   ├── l - 相对行号开关
│   ├── L - 行号开关
│   ├── m - Markdown 预览（浏览器）
│   ├── n - 关闭所有通知
│   ├── r - UI 重绘
│   ├── R - UI 重绘（并清除多光标残留）
│   ├── s - 按键显示开关
│   ├── S - 平滑滚动开关
│   ├── t - Treesitter 开关
│   ├── w - 软换行开关
│   ├── W - 相同单词高亮开关
│   ├── z - 窗口最大化开关
│   └── Z - Zen 模式开关
├── z - Zoxide
├── . - 临时缓冲区
└── / (Grep)
    ├── b - Grep 缓冲区
    ├── l - 搜索当前缓冲区的文本行
    ├── w - Grep 光标下单词
    └── / - Grep
```

</details>

### 其他快捷键

**移动与导航**

- `jk` - 退出插入模式
- `xx` - Flash 跳转
- `X` - Flash treesitter 搜索
- `xw` / `xr` - Flash 跳转到光标下单词 / 恢复上次搜索
- `xh` / `xl` - Flash 跳转到词首 / 词尾
- `xj` / `xk` - Flash 跳转到下方 / 上方某行
- `r` / `R`（operator-pending 模式）- 远程 Flash / treesitter 搜索
- `Ctrl+s`（命令行模式）- Flash 搜索开关
- `;` / `,` - 重复上次文本对象移动
- `Shift+h` / `Shift+l` - 上一个/下一个缓冲区
- `Ctrl+h` / `Ctrl+j` / `Ctrl+k` / `Ctrl+l` - 在 Rex 会话内，
  rex-navigator.nvim（本地开发插件）先在 Neovim 分屏间导航，
  到达边缘后切换到 Rex 面板。Rex 之外这些键保持默认行为。
- `]h` / `gh` - 下一个 hunk
- `[h` / `gH` - 上一个 hunk
- `]H` / `[H` - 最后一个/第一个 hunk

**文本对象与编辑**

- `ciq`、`dab`、`yiw` - 增强文本对象（mini.ai）
- `saiw"`、`sr'"`、`sd'` - 包围操作（mini.surround）
- `E` / `B` - 跳到行尾/行首
- `w` / `e` / `b` / `ge` - 子词感知的单词移动（nvim-spider）
- `<leader>v`（可视模式）- 将精确的选区引用
  （`@path :L142-L149` 或 `@path :L146:C7-L148:C9`）复制到剪贴板
- `<b` / `>b` - 在标签栏中左移/右移当前缓冲区（可在按键前输入移动次数）
- `zh` / `zl` / `zH` / `zL` - 进入横向滚动模式；持续按
  `h`/`l`（或 `H`/`L`）滚动，按其他任意键退出
- `Ctrl+s` - 保存文件；`Ctrl+c`（可视）/ `Ctrl+v`（插入）- 系统剪贴板复制/粘贴

**搜索与替换**

- `<localleader>r`（默认 `\r`，普通模式）- 全项目搜索替换（grug-far.nvim）

**文件类型**

- CSV：表格视图自动开启。大文件使用采样列宽。
  用 `:CsvViewToggle` 切换视图，`Tab` / `Shift+Tab` 在字段间移动。
- Markdown：Markview 渲染内联混合预览；`<leader>um` 打开
  浏览器预览（live-preview.nvim）

**AI**

- `Tab`（普通模式）- 跳转或应用下一条编辑建议（sidekick.nvim NES）
- `Ctrl+.` - Sidekick CLI 窗口开关（普通/终端/插入/可视模式）
- `Ctrl+y` / `Ctrl+w` - 接受 Copilot 建议/单词
- `Esc` - 忽略 Copilot 建议

**终端**

- `Ctrl+/` - 打开终端

### VSCode 快捷键

<details>
<summary> 点击展开 </summary>

```text
<leader>
├── <Space> / ff (文件) - 快速打开文件
├── a - 活动栏开关
├── aa - 辅助栏开关
├── b (缓冲区)
│   ├── d - 关闭缓冲区
│   ├── o - 关闭其他缓冲区
│   ├── a - 关闭所有缓冲区
│   ├── l - 关闭左侧缓冲区
│   ├── r - 关闭右侧缓冲区
│   ├── < - 缓冲区左移
│   └── > - 缓冲区右移
├── e - 侧边栏开关
├── l (LSP)
│   ├── f - 格式化文档（普通模式）/ 格式化选区（可视模式）
│   └── n - 重命名符号
├── o (大纲)
│   ├── o - 聚焦大纲
│   └── v - 大纲可见性开关
└── u (UI)
    └── z - Zen 模式开关
```

</details>

**移动与导航**

- `xx` - Flash 跳转
- `X` - Flash treesitter 搜索
- `xw` / `xr` - Flash 跳转到光标下单词 / 恢复上次搜索
- `xh` / `xl` - Flash 跳转到词首 / 词尾
- `xj` / `xk` - Flash 跳转到下方 / 上方某行
- `Shift+h` - 上一个缓冲区
- `Shift+l` - 下一个缓冲区
- `Ctrl+h` / `Ctrl+l` - 切换到左侧/右侧窗口（VSCode 的 `keybindings.json` 中也有对应设置）
- `Ctrl+o` / `Ctrl+i` - 后退/前进跳转历史
- `]d` / `[d` - VSCode 侧最初把它们映射为下一个/上一个诊断；
  nvim-treesitter-textobjects 初始化后，它们跳转到下一个/上一个条件语句开头。
- `]D` / `[D` - 下一个/上一个条件语句结尾（treesitter）
- `za` - 折叠开关

**编辑**

- `u` / `Ctrl+r` - 撤销/重做
- `Ctrl+d` / `Ctrl+u` - 光标向下/向上移动 5 行
- `Ctrl+y` - 接受内联建议（VSCode 原生）

**文本对象**

- `ciq`、`dab`、`yiw` - 增强文本对象
- `saiw"`、`sr'"`、`sd'` - 包围操作

**Jupyter Notebook 单元格操作**

- `l` - 编辑当前单元格
- `c` - 将 Markdown 单元格转为代码单元格
- `y` - 复制单元格
- `p` - 粘贴单元格
- `Ctrl+Backspace` - 清除所有单元格输出
- `Alt+Backspace` - 清除当前单元格输出
- `Ctrl+j Ctrl+k` - 退出单元格编辑模式，或根据上下文展开/折叠单元格输入区
- `Ctrl+Shift+Alt+C` - 折叠所有单元格输入区
- `Shift+Alt+Backspace` - 重启内核
- `Alt+h` / `Alt+l` - 折叠/展开 Notebook 单元格

**终端**

- `Ctrl+/` - 内置终端开关
- `Ctrl+Shift+=` - 面板最大化开关
- `Ctrl+Backtick` - 集成终端未聚焦时打开外部终端

## 试用

设置一个不同的 `NVIM_APPNAME`，即可在隔离的 Neovim 环境中运行，
不影响你现有的配置、插件或会话：

```bash
jj git clone https://github.com/RicardoRyn/nvim "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-rr"
NVIM_APPNAME=nvim-rr nvim
```

> 国内用户可以尝试这些镜像：
>
> - [Gitee](https://gitee.com/RicardoRyn/nvim)
> - [Codeberg](https://codeberg.org/RicardoRyn/nvim)
> - [Tangled](https://tangled.org/ricardoryn.tngl.sh/nvim)

首次启动后：

1. 打开 `:Mason`，检查 `plugin/mason_nvim.lua` 中列出的语言服务器、
   格式化器和调试适配器的自动安装情况。
2. 安装完成后，运行 `:checkhealth` 验证依赖和 LSP 配置。
3. 按需自行定制。

> [!IMPORTANT]
> 如果首次启动时遇到大量报错，
> 可能是 `vim.pack` 安装过程中网络问题导致部分插件安装失败。
> 这种情况下只需重启 Neovim。
> 本配置会自动清理 `stdpath("data")/site/pack/core/opt` 下
> 安装失败留下的空插件目录，并重试安装这些插件。
>
> 请使用 Neovim 稳定版；不覆盖 nightly 版本。

## 许可证

如有建议，欢迎提 [issue](https://github.com/RicardoRyn/nvim/issues) 或提交 [PR](https://github.com/RicardoRyn/nvim/pulls)。

---

[MIT 许可证](https://github.com/RicardoRyn/nvim/blob/main/LICENSE)
