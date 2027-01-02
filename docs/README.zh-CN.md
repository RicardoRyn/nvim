# 我的 Neovim 配置

[English](../README.md) | 简体中文

> [!IMPORTANT]
> 这不是 Neovim 发行版，而是我个人在用的配置，分享出来供大家参考。
>
> 本配置使用内置插件管理器 `vim.pack` 以及 `vim._core.ui2` 消息界面。
> 需要 Neovim 0.13 或更高版本。
> 请使用 Neovim 稳定版；不覆盖 nightly 版本。

![nvim](assets/nvim.png)

## 试用

设置一个不同的 `NVIM_APPNAME`，即可在隔离的 Neovim 环境中运行，
不影响现有的配置、插件或会话：

```bash
# 使用 jj
jj git clone https://github.com/RicardoRyn/nvim "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-rr"
NVIM_APPNAME=nvim-rr nvim

# 或
# 使用 git
git clone https://github.com/RicardoRyn/nvim "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-rr"
NVIM_APPNAME=nvim-rr nvim
```

> 其他镜像：
>
> - [Gitee](https://gitee.com/RicardoRyn/nvim)（适用于中国用户）
> - [Codeberg](https://codeberg.org/RicardoRyn/nvim)
> - [Tangled](https://tangled.org/ricardoryn.tngl.sh/nvim)

首次启动后：

1. 打开 `:Mason`，检查 `plugin/mason_nvim.lua` 中列出的语言服务器、
   格式化器和调试适配器的自动安装情况。
2. 安装完成后，运行 `:checkhealth` 验证依赖和 LSP 配置。
3. 按需自行定制。

> [!NOTE]
> 如果因网络问题导致 `vim.pack` 部分插件安装失败，
> 只需重启 Neovim。
> 本配置会自动清理 `stdpath("data")/site/pack/core/opt` 下
> 安装失败留下的空插件目录，并重新尝试安装这些插件。

## 特性

### 插件管理

插件由 `vim.pack` 管理；插件列表位于 `lua/config/pack.lua`。
各插件的配置放在 `plugin/` 目录中，每个插件对应一个配置文件，文件名严格遵循 `<插件名>.lua` 的格式，并将插件名中的所有非字母和数字字符替换为 `_`。
例如，`venv-selector.nvim` 对应的配置文件名应为 `venv_selector_nvim.lua`。

已安装但未在 `active_specs` 中声明的插件会被视为孤儿插件，并在下次启动 Neovim 时自动删除。
如果想停用某个插件但保留已安装的文件，请将其从 `active_specs` 移到 `disabled_specs`。
其中的插件不会加载，也不会被当作孤儿插件清理。

| 命令                              | 快捷键       | 说明                         |
| --------------------------------- | ------------ | ---------------------------- |
| `:packupdate ++offline [name...]` | `<leader>Ps` | 只查看本地已知的更新，不拉取 |
| `:packupdate [name...]`           | `<leader>Pu` | 拉取更新，应用前先审查       |
| `:packupdate! [name...]`          | `<leader>PU` | 跳过确认，直接应用更新       |
| `:packdel <name...>`              | 无           | 删除指定的未激活插件         |

### 启动速度

自定义 `:StartupTime` 命令。

`:StartupTime` 本身不做任何测量。它读取 `nvim --startuptime <log_file>` 写出的日志，
并报告最后一条 `--- NVIM STARTED ---` 行上的耗时。
**所以须用 `--startuptime` 启动 Neovim**，或通过 `NVIM_STARTUP_LOG` 指向该日志路径。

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

### Treesitter

本配置使用 [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) 管理 Tree-sitter 解析器及其查询文件，
为 Neovim 提供基于语法树的编辑功能。
独立运行时会自动安装 `plugin/nvim_treesitter.lua` 中列出的解析器，并在当前文件类型有可用解析器时启用高亮。

安装解析器前，请确保 `PATH` 中有 [tree-sitter-cli](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md)。
如果你使用 cargo：

```bash
cargo install --locked tree-sitter-cli # 从源码构建
# 或
cargo binstall tree-sitter-cli # 使用 cargo-binstall
```

### LSP

`lua/config/lsp.lua` 通过 `vim.lsp.enable()` 启用六个语言服务器：

- `lua_ls`
- `pyright`
- `bashls`
- `marksman`
- `rust_analyzer`
- `texlab`

> 服务器的默认配置来自 [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)，
> 服务器本身由 [mason.nvim](https://github.com/mason-org/mason.nvim) 安装和管理。
>
> 编辑 `plugin/mason_nvim.lua` 中的安装列表，即可去掉不需要的服务器
> 或添加其他服务器。

需要调整某个服务器的默认项时，在 `after/lsp/<服务器名>.lua` 中写覆盖配置，
该文件返回的配置会与 nvim-lspconfig 的默认值合并（示例见 `after/lsp/lua_ls.lua`）。
字典型的字段（`settings`）会深度合并，列表字段（`filetypes`、`cmd`、
`root_markers`）则整体替换。

### 自定义模块

有些小功能不必单独装插件，由下面这些自定义模块实现：

| 模块               | 说明                                                                                                                                      |
| ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------- |
| `sessions`         | 按工作目录保存和恢复会话（见 `plugin/sessions.lua`）                                                                                      |
| `buffer_actions`   | 循环切换、移动、关闭和固定缓冲区；状态存于 `vim.t.buffer_actions_order` 与 `vim.b.buffer_actions_pinned`（见 `lua/utils/buffer_actions`） |
| `tab_actions`      | 重命名 Tab，并跨会话保存名称（见 `lua/utils/tab_actions.lua`）                                                                            |
| `csv_view`         | CSV 渲染、固定表头、大文件采样列宽（见 `lua/utils/csv_view`）                                                                             |
| `heirline`         | 状态栏组件与标签栏（bufferline / tabpages）构建块（见 `lua/utils/heirline`）                                                              |
| `lazy`             | 只在首次按下映射键或执行命令时才运行插件初始化（见 `lua/utils/lazy`）                                                                     |
| `markdown_preview` | 在 Rex 窗格中预览当前 Markdown 文件：`<leader>um` 打开，再按一次关闭（见 `lua/utils/markdown_preview`）                                   |
| `mini_nvim`        | 部分 `mini.nvim` 插件的扩展：`mini.files` 辅助功能、PNG 预览与 clue 集成（见 `lua/utils/mini_nvim`）                                      |
| `snacks_nvim`      | `snacks.nvim` 的配置与扩展：选择器、缩进、todo、图片、调试工具、Yazi 集成（见 `lua/utils/snacks_nvim`）                                   |
| `icons.lua`        | 图标字形映射（diff、诊断、DAP 等）（见 `lua/utils/icons.lua`）                                                                            |
| `jj_status`        | 异步读取当前修订的 `jj` 状态，供状态栏（Heirline）使用（见 `lua/utils/jj_status.lua`）                                                    |
| `flash_nvim`       | 为 `flash.nvim` 增加拼音匹配：输入 `nihao` 或 `nh` 即可跳转到「你好」（见 `lua/utils/flash_nvim`）                                        |
| `copy_reference`   | 复制 `@path` 引用到剪贴板：`<leader>vf` 复制当前文件/选区，`<leader>vb` 复制所有已列出的 buffer（见 `lua/utils/copy_reference.lua`）      |
| `snippets`         | `mini.snippets` 加载器：来自 `snippets/` 的语言片段 + LSP 片段服务器（见 `lua/utils/snippets.lua`）                                       |
| `special_mode`     | jj、hunk.nvim 的 diff/merge 启动：跳过 tabline、buffer/tab 快捷键与会话（见 `lua/utils/special_mode.lua`）                                |
| `system`           | 系统检测（Windows / macOS / Linux 及具体发行版）（见 `lua/utils/system.lua`）                                                             |

> `lua/utils/deprecations/` 存放旧配置。
> 这些文件永远不会被加载，仅作为备份和参考保留。
> 不需要的话可以直接删除该目录。

#### 本地开发插件

自用的开发中插件不经过 `vim.pack` 管理，而是放在
`stdpath("data")/site/pack/dev/opt/<插件名>` 下，由 `lua/config/pack.lua`
中的 `dev_specs` 列表经 `packadd` 加载：

- **jj-squash-hunk.nvim** — 将光标下的改动块（hunk），或与可视选区重叠的
  所有改动块，合并到父变更 `@-`。在 jj 仓库的缓冲区里直接按 `ga`
  （`mini.diff` 的 apply，支持操作符和可视选区）或执行 `:JJSquashHunk` 触发。
- **translate.nvim** — 调用本地模型翻译文本（`<leader>at` 翻译单词或选区，
  `<leader>aS` 保存译文）。
- **rex-navigator.nvim** — 让 `<Ctrl+h>` / `<Ctrl+j>` / `<Ctrl+k>` / `<Ctrl+l>`
  的窗口导航能跨 Neovim 窗格和 Rex 窗格。

### VSCode 集成

<details>
<summary> 点击展开 </summary>

本配置通过 [VSCode Neovim](https://github.com/vscode-neovim/vscode-neovim)
支持在 VSCode 中进行模式化编辑。

> 我平时需要编辑 Jupyter Notebook，而 Neovim 对它的支持有限。
> 所以我用 VSCode 编辑 Notebook，再通过这个扩展保留熟悉的 Neovim 操作方式。

#### 设置

1. **从 VSCode 市场安装 `VSCode Neovim` 扩展**。

2. **在 VSCode 设置（`settings.json`）中配置该扩展**：

   ```jsonc
   {
     // vscode-neovim
     "vscode-neovim.neovimClean": false,
     "extensions.experimental.affinity": {
       "asvetliakov.vscode-neovim": 1,
     },
     "vscode-neovim.compositeKeys": {
       "jk": {
         "command": "vscode-neovim.escape",
       },
     },
   }
   ```

3. 为了获得更好的体验，还需要在 VSCode 的 `keybindings.json` 中配置一些快捷键。
   参考仓库中的 [keybindings.json](Code/keybindings.json)。

#### VSCode 中可用的插件

`vim.pack` 在两种环境中添加相同的插件声明。大多数插件配置脚本在
`vim.g.vscode` 被设置时会跳过初始化，把界面和终端留给 VSCode。
只有以下编辑类插件会在 VSCode 中配置：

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

</details>

## 项目结构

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
│   ├── neogen/               # Neogen 注释模板
│   │   └── python/           # Python 文档字符串模板
│   └── utils/                # 工具模块
│       ├── buffer_actions/   # 缓冲区管理
│       ├── csv_view/         # CSV 查看器（列对齐、固定表头、大文件）
│       ├── deprecations/     # 归档配置（不加载）
│       ├── flash_nvim/       # flash.nvim 拼音匹配
│       ├── heirline/         # Heirline 状态栏/标签栏组件
│       ├── lazy/             # 延迟插件初始化，直到按键或命令被使用
│       ├── markdown_preview/ # Markdown 预览（Rex 窗格）
│       ├── mini_nvim/        # mini.files 辅助功能、PNG 预览与 clue 集成
│       ├── snacks_nvim/      # Snacks.nvim 配置
│       ├── copy_reference.lua # 复制文件/选区引用到剪贴板
│       ├── icons.lua         # 图标映射
│       ├── jj_status.lua     # JJ 状态
│       ├── snippets.lua      # mini.snippets 加载器（语言片段 + LSP 服务器）
│       ├── special_mode.lua  # 特殊模式检测（如 jj desc、hunk.nvim 的 jj split）
│       ├── system.lua        # 系统检测（Windows/Mac/Linux）
│       └── tab_actions.lua   # 标签页重命名，名称随会话保存
│
├── plugin/                   # 各插件配置 + 自定义脚本
│   ├── sessions.lua          # 会话管理器
│   └── ...（每个插件一个文件）
│
├── docs/                     # 截图资源 + VSCode 快捷键参考
├── ftplugin/                 # 文件类型设置
│
├── after/                    # 对默认配置的补充与覆盖
│   ├── ftplugin/             # 指定文件类型下额外加载的配置
│   ├── lsp/                  # 语言服务器配置覆盖（与 nvim-lspconfig 默认值合并）
│   └── queries/              # treesitter 查询覆盖
│
└── snippets/                 # 自定义代码片段
```

## 快捷键

Leader 键是 `<Space>`，local leader 键是 `\`。

### Leader 快捷键

<details>
<summary> 点击展开 </summary>

```text
<leader>
├── <Space> -- 查找文件
├── a (AI)
│   ├── a - cxRefine 应用建议
│   ├── A - cxRefine 应用全部建议
│   ├── c - cxRefine 取消检查
│   ├── C - Copilot 自动补全开关
│   ├── d - cxRefine 忽略建议
│   ├── n - cxRefine 下一个建议
│   ├── p - cxRefine 上一个建议
│   ├── r - cxRefine 检查语法与润色（整篇或选区）
│   ├── s - cxRefine 显示建议卡片
│   ├── S - 保存译文
│   ├── t - 翻译光标下单词或选区
│   └── x - cxRefine 清除建议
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
│   ├── m - 在单行与多行之间切换（mini.splitjoin）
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
│   ├── C - 切换 CSV 视图
│   ├── d - 诊断开关
│   ├── D - 聚焦变暗开关
│   ├── h - 内联提示开关
│   ├── i - 缩进指示开关
│   ├── l - 相对行号开关
│   ├── L - 行号开关
│   ├── m - Markdown 预览（Rex 窗格）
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
├── v - 复制文件或选区引用
├── w - 窗口命令（<C-w> 前缀）
├── y - Yazi 文件管理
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
- `j` / `k` - 按屏幕行移动；`gj` / `gk` - 按缓冲区中的实际行移动
- `Ctrl+方向键` - 调整当前分屏大小
- `xx` - Flash 跳转
- `X` - Flash treesitter 搜索
- `xw` / `xr` - Flash 跳转到光标下单词 / 恢复上次搜索
- `xh` / `xl` - Flash 跳转到词首 / 词尾
- `xj` / `xk` - Flash 跳转到下方 / 上方某行
- `r` / `R`（操作符等待模式）- 远程 Flash / Tree-sitter 搜索（`R` 也可在可视模式使用）
- `Ctrl+s`（命令行模式）- Flash 搜索开关
- `;` / `,` - 向前/向后重复上次 Tree-sitter 跳转
- `Shift+h` / `Shift+l` - 上一个/下一个缓冲区
- `Ctrl+h` / `Ctrl+j` / `Ctrl+k` / `Ctrl+l` - 向左、下、上、右切换 Neovim 窗口（兼容 Rex pane）。
- `gh` / `gH` - 下一个 / 上一个 hunk
- `]H` / `[H` - 最后一个 / 第一个 hunk
- `gp` - 预览光标下的 hunk

**文本对象与编辑**

- `ciq` / `daB` - 修改引号内文本 / 删除整个缓冲区的内容（见 `plugin/mini_ai.lua` 与 `plugin/nvim_treesitter_textobjects.lua`）
- `saiw"`、`sr'"`、`sd'` - 包围操作（见 `plugin/mini_surround.lua`）
- `E` / `B` - 跳到行尾/行首
- `w` / `e` / `b` / `ge` - 子词感知的单词移动（见 `plugin/nvim_spider.lua`）
- `ga` / `gr` - 应用 / 重置 hunk（在 jj 仓库里，`ga` 会把 hunk 或可视选区 squash 进 `@-`，见 `plugin/mini_diff.lua`）
- `]e` / `[e` - cxRefine 下一个 / 上一个建议
- `<leader>vf` - 普通模式复制当前文件的 `@path` 引用；可视模式复制带范围的引用，例如 `@path :L146:C7-L148:C9`。
- `<leader>vb` - 按行复制所有已列出 buffer 的路径；可视模式下，只有当前 buffer 的引用附带所选行列范围。
- `<b` / `>b` - 在标签栏中左移/右移当前缓冲区（可在按键前输入移动次数）
- `zh` / `zl` / `zH` / `zL` - 进入横向滚动模式；持续按 `h`/`l`（或 `H`/`L`）滚动，按其他任意键退出

**搜索与替换**

- `<localleader>r`（默认 `\r`，普通模式）- 全项目搜索替换（见 `plugin/grug_far_nvim.lua`）

**文件类型**

- CSV：表格视图自动开启。大文件使用采样列宽。
  用 `:CsvViewToggle`（或 `<leader>uC`）切换视图，`Tab` / `Shift+Tab` 在字段间移动。
- Markdown：Markview 渲染内联混合预览；`<leader>um` 在 Rex 窗格中打开
  当前文件的渲染预览，再按一次关闭（需要 Rex 和 Markdown Preview 的 Rex 插件）
- 列宽提示：`ftplugin/` 按文件类型设置 `colorcolumn`（如 Python 79、Lua 120、Rust 100、TeX 80）

**AI建议**

- `Ctrl+y` / `Ctrl+w` - 接受整条建议 / 仅接受下一个单词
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
- `za` - 折叠开关

**编辑**

- `u` / `Ctrl+r` - 撤销/重做
- `Ctrl+d` / `Ctrl+u` - 光标向下/向上移动 5 个屏幕行
- `Ctrl+y` - 接受内联建议（VSCode 原生）
- `Tab` - 接受当前可见的下一步编辑建议（VSCode 原生）

**文本对象**

- `ciq` / `daB` - 修改引号内文本 / 删除整个缓冲区的内容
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

</details>

## 贡献

如有建议，欢迎提 [issue](https://github.com/RicardoRyn/nvim/issues) 或提交 [PR](https://github.com/RicardoRyn/nvim/pulls)。

## 许可证

[MITNC-1.1](../LICENSE)
