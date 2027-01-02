# My Neovim Configuration

English | [简体中文](docs/README.zh-CN.md)

> [!IMPORTANT]
> This is NOT a Neovim distribution, but my personal configuration, shared for reference.
>
> This config uses the built-in `vim.pack` plugin manager and the `vim._core.ui2` message UI.
> Requires Neovim 0.13 or later.
> Please use the stable release of Neovim; nightly versions are not supported.

![nvim](docs/assets/nvim.png)

## Try It

Set a different `NVIM_APPNAME` to run in an isolated Neovim environment without
affecting existing config, plugins, or sessions:

```bash
# use jj
jj git clone https://github.com/RicardoRyn/nvim "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-rr"
NVIM_APPNAME=nvim-rr nvim

# or
# use git
git clone https://github.com/RicardoRyn/nvim "${XDG_CONFIG_HOME:-$HOME/.config}/nvim-rr"
NVIM_APPNAME=nvim-rr nvim
```

> Other mirrors:
>
> - [Gitee](https://gitee.com/RicardoRyn/nvim) (For Chinese users)
> - [Codeberg](https://codeberg.org/RicardoRyn/nvim)
> - [Tangled](https://tangled.org/ricardoryn.tngl.sh/nvim)

After the first launch:

1. Open `:Mason` and check the automatic installation of the language servers,
   formatters, and debug adapters listed in `plugin/mason_nvim.lua`.
2. Once installation finishes, run `:checkhealth` to verify dependencies and
   the LSP setup.
3. Customize as needed.

> [!NOTE]
> If network issues prevent `vim.pack` from installing some plugins,
> simply restart Neovim.
> This config automatically cleans up empty plugin directories left by failed
> installs under `stdpath("data")/site/pack/core/opt` and tries again to
> install those plugins.

## Features

### Plugin Management

Plugins are managed by `vim.pack`; the plugin list lives in `lua/config/pack.lua`.
Each plugin's configuration is placed in the `plugin/` directory, with one configuration file per plugin.
File names must strictly follow the `<plugin-name>.lua` format,
replacing all non-alphanumeric characters in the plugin name with `_`.
For example, the configuration file for `venv-selector.nvim` should be named `venv_selector_nvim.lua`.

Installed plugins that are not declared in `active_specs` are treated as
orphans and automatically deleted the next time Neovim starts.
To disable a plugin but keep its installed files, move it from `active_specs`
to `disabled_specs`. Plugins there are neither loaded nor cleaned up as orphans.

| Command                           | Keymap       | Description                                   |
| --------------------------------- | ------------ | --------------------------------------------- |
| `:packupdate ++offline [name...]` | `<leader>Ps` | Review locally known updates without fetching |
| `:packupdate [name...]`           | `<leader>Pu` | Fetch updates and review them before applying |
| `:packupdate! [name...]`          | `<leader>PU` | Apply updates without confirmation            |
| `:packdel <name...>`              | none         | Delete the specified inactive plugins         |

### Startup

Customize the `:StartupTime` command.

`:StartupTime` does not measure anything itself. It reads the log written by
`nvim --startuptime <log_file>` and reports the time on the last
`--- NVIM STARTED ---` line, **so you have to start Neovim with
`--startuptime`**, or point it at the log path through `NVIM_STARTUP_LOG`.

Typing `nvim --startuptime <log_file>` by hand gets tedious, so you can wrap
`nvim` in `.bashrc` to pass the log on every launch and remove it on exit:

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

This config uses [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
to manage Tree-sitter parsers and their queries, which gives Neovim
syntax-tree-based editing features. Standalone Neovim automatically installs
the parsers listed in `plugin/nvim_treesitter.lua` and enables highlighting
when a parser is available for the current filetype.

Before installing parsers, make sure
[tree-sitter-cli](https://github.com/tree-sitter/tree-sitter/blob/master/crates/cli/README.md)
is on your `PATH`.
If you use cargo:

```bash
cargo install --locked tree-sitter-cli # build it from source
# or
cargo binstall tree-sitter-cli # with cargo-binstall
```

### LSP

`lua/config/lsp.lua` enables six language servers through `vim.lsp.enable()`:

- `lua_ls`
- `pyright`
- `bashls`
- `marksman`
- `rust_analyzer`
- `texlab`

> The default per-server configuration comes from
> [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig), while the servers
> themselves are installed and managed by [mason.nvim](https://github.com/mason-org/mason.nvim).
>
> Edit the installation list in `plugin/mason_nvim.lua` to remove servers you
> don't need or add others.

To change a server's defaults, put an override in `after/lsp/<server-name>.lua`.
The config that file returns is merged into the nvim-lspconfig defaults (see
`after/lsp/lua_ls.lua` for an example). Dict fields (`settings`) are
deep-merged, list fields (`filetypes`, `cmd`, `root_markers`) are replaced as a
whole.

### Custom Modules

Some features are too simple to warrant a full plugin. These custom modules
provide them instead:

| Module             | Description                                                                                                                                                     |
| ------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `sessions`         | Save and restore sessions per working directory (see `plugin/sessions.lua`)                                                                                     |
| `buffer_actions`   | Cycle, move, close, and pin buffers; state lives in `vim.t.buffer_actions_order` and `vim.b.buffer_actions_pinned` (see `lua/utils/buffer_actions`)             |
| `tab_actions`      | Rename tabs and persist their names across sessions (see `lua/utils/tab_actions.lua`)                                                                           |
| `csv_view`         | CSV rendering, sticky header, sampled column widths for large files (see `lua/utils/csv_view`)                                                                  |
| `heirline`         | Statusline components and tabline (bufferline / tabpages) building blocks (see `lua/utils/heirline`)                                                            |
| `lazy`             | Run plugin setup on the first mapped key or command only (see `lua/utils/lazy`)                                                                                 |
| `markdown_preview` | Preview the current Markdown file in a Rex pane: `<leader>um` opens it, a second press closes it (see `lua/utils/markdown_preview`)                             |
| `mini_nvim`        | Extensions for some `mini.nvim` plugins: `mini.files` helpers, PNG previews, and clue integration (see `lua/utils/mini_nvim`)                                   |
| `snacks_nvim`      | `snacks.nvim` setup and extensions: pickers, indent, todos, images, debug tools, Yazi integration (see `lua/utils/snacks_nvim`)                                 |
| `icons.lua`        | Icon glyph mappings (diff, diagnostics, DAP, etc.) (see `lua/utils/icons.lua`)                                                                                  |
| `jj_status`        | Asynchronous read of the current revision's `jj` status for the statusline (Heirline) (see `lua/utils/jj_status.lua`)                                           |
| `flash_nvim`       | Pinyin matching for `flash.nvim`: type `nihao` or `nh` to jump to 你好 (see `lua/utils/flash_nvim`)                                                             |
| `copy_reference`   | Copy `@path` references to the clipboard: `<leader>vf` for the current file/selection, `<leader>vb` for all listed buffers (see `lua/utils/copy_reference.lua`) |
| `snippets`         | `mini.snippets` loader: Language snippets from `snippets/` + LSP snippet server (see `lua/utils/snippets.lua`)                                                  |
| `special_mode`     | Diff/merge launches (jj, hunk.nvim): skip tabline, buffer/tab mappings and sessions (see `lua/utils/special_mode.lua`)                                          |
| `system`           | System detection (Windows / macOS / Linux and the specific distro) (see `lua/utils/system.lua`)                                                                 |

> `lua/utils/deprecations/` holds old configurations.
> None of these files is ever loaded; they are kept only as backups and references.
> Delete the folder if you don't want it.

#### Local Development Plugins

Plugins of my own that are still in development are not managed by `vim.pack`.
They live under `stdpath("data")/site/pack/dev/opt/<plugin-name>` and are loaded
with `packadd` from the `dev_specs` list in `lua/config/pack.lua`:

- **jj-squash-hunk.nvim** — squash the hunk under the cursor, or all hunks
  overlapping a visual selection, into the parent change `@-`. In a jj repository
  buffer, press `ga` (the `mini.diff` apply, works as an operator and on visual
  selections) or run `:JJSquashHunk`.
- **translate.nvim** — translate text with a local model (`<leader>at`
  translates the word or selection, `<leader>aS` saves the translation).
- **rex-navigator.nvim** — lets `<Ctrl+h>` / `<Ctrl+j>` / `<Ctrl+k>` /
  `<Ctrl+l>` navigation span Neovim panes and Rex panes.

### VSCode Integration

<details>
<summary> Click to expand </summary>

This configuration supports modal editing in VSCode through
[VSCode Neovim](https://github.com/vscode-neovim/vscode-neovim).

> I regularly need to edit Jupyter Notebooks, and Neovim's support for them is
> limited. So I edit notebooks in VSCode and keep my familiar Neovim workflow
> through this extension.

#### Setup

1. **Install the `VSCode Neovim` extension** from the VSCode Marketplace.

2. **Configure the extension** in your VSCode settings (`settings.json`):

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

3. For a better experience, add the recommended keybindings to VSCode's
   `keybindings.json`. See [keybindings.json](Code/keybindings.json) in this repo.

#### Available Plugins in VSCode

`vim.pack` adds the same plugin specs in both environments. Most plugin
configuration scripts skip setup when `vim.g.vscode` is set, leaving the UI
and terminal to VSCode. Only the following editing plugins are configured
in VSCode:

- **flash.nvim** - Fast cursor jumping
- **mini.ai** - Enhanced text objects for smarter editing
- **mini.bracketed** - Jump to previous/next targets with `[` / `]`
- **mini.misc** - Helper utilities (`safely` deferred/lazy setup)
- **mini.move** - Move selections and lines in any direction
- **mini.operators** - Sort, replace, duplicate, evaluate text
- **mini.pairs** - Auto-close brackets and quotes
- **mini.splitjoin** - Code splitting and joining
- **mini.surround** - Quick surround operations (add/delete/change)
- **nvim-spider** - Subword-aware `w`/`e`/`b`/`ge` motions
- **nvim-treesitter-textobjects** - Treesitter-based text objects

For the main VSCode-specific bindings, see [VSCode Keymaps](#vscode-keymaps) below.

</details>

## Project Structure

```text
~/.config/nvim/
├── init.lua                  # Entry point
├── nvim-pack-lock.json       # Plugin version lock
├── stylua.toml               # Lua formatter config
├── .luarc.json               # Lua LSP config
├── .github/                  # CI workflows
│
├── lua/
│   ├── config/               # Core configuration
│   │   ├── autocmds.lua      # Auto commands
│   │   ├── keymaps.lua       # Key mappings
│   │   ├── lsp.lua           # LSP servers enable + LspAttach keymaps
│   │   ├── options.lua       # Neovim options
│   │   └── pack.lua          # vim.pack plugin specs
│   │
│   ├── neogen/               # Neogen annotation templates
│   │   └── python/           # Python docstring templates
│   └── utils/                # Utility modules
│       ├── buffer_actions/   # Buffer management
│       ├── csv_view/         # CSV viewer (aligned columns, sticky header, large files)
│       ├── deprecations/     # Archived configurations (not loaded)
│       ├── flash_nvim/       # Pinyin matching for flash.nvim
│       ├── heirline/         # Heirline statusline/tabline components
│       ├── lazy/             # Defer plugin setup until a key or command is used
│       ├── markdown_preview/ # Markdown preview (Rex pane)
│       ├── mini_nvim/        # mini.files helpers, PNG preview, and clue integration
│       ├── snacks_nvim/      # Snacks.nvim configuration
│       ├── copy_reference.lua # Copy file/selection reference to clipboard
│       ├── icons.lua         # Icon mappings
│       ├── jj_status.lua     # JJ status
│       ├── snippets.lua      # mini.snippets loader (language snippets + LSP server)
│       ├── special_mode.lua  # Special mode detection (e.g. jj desc, jj split by hunk.nvim)
│       ├── system.lua        # System detection (Windows/Mac/Linux)
│       └── tab_actions.lua   # Tab rename, names saved with the session
│
├── plugin/                   # Per-plugin configs + custom scripts
│   ├── sessions.lua          # Session manager
│   └── ... (one file per plugin)
│
├── docs/                     # Screenshot assets + VSCode keybindings reference
├── ftplugin/                 # Filetype-specific settings
│
├── after/                    # Additions and overrides for the defaults
│   ├── ftplugin/             # Extra config loaded for specific filetypes
│   ├── lsp/                  # Language server overrides (merged with nvim-lspconfig defaults)
│   └── queries/              # Tree-sitter query overrides
│
└── snippets/                 # Custom snippets
```

## Keymaps

Leader is `<Space>` and local leader is `\`.

### Leader Keymaps

<details>
<summary> Click this </summary>

```text
<leader>
├── <Space> -- Find files
├── a (AI)
│   ├── a - cxRefine apply suggestion
│   ├── A - cxRefine apply all suggestions
│   ├── c - cxRefine cancel check
│   ├── C - Toggle Copilot auto trigger
│   ├── d - cxRefine dismiss suggestion
│   ├── n - cxRefine next suggestion
│   ├── p - cxRefine previous suggestion
│   ├── r - cxRefine check grammar and fluency (buffer or selection)
│   ├── s - cxRefine show suggestion card
│   ├── S - Save translation
│   ├── t - Translate word under cursor or selection
│   └── x - cxRefine clear suggestions
├── b (Buffer)
│   ├── a - Buffer delete all
│   ├── b - Buffer delete pick
│   ├── d - Buffer delete
│   ├── l - Buffer delete left
│   ├── o - Buffer delete other
│   ├── p - Buffer pin toggle
│   ├── r - Buffer delete right
│   ├── < - Buffer move left
│   └── > - Buffer move right
├── d (Debug / DAP)
│   ├── b - Debug breakpoint
│   ├── B - Debug conditional breakpoint
│   ├── c - Debug run to cursor
│   ├── C - Debug clear breakpoints
│   ├── d - Debug disconnect (terminate debuggee)
│   ├── D - Debug disconnect (keep debuggee running)
│   ├── h - Debug hover
│   ├── i - Debug step into
│   ├── k - Debug step out (same as <leader>dO)
│   ├── l - Debug launch OSV server
│   ├── o - Debug step over
│   ├── O - Debug step out
│   ├── r - Debug restart
│   ├── R - Debug toggle REPL
│   ├── s - Debug start/continue
│   ├── t - Debug terminate session
│   ├── u - Debug toggle UI
│   ├── v - Debug toggle virtual text
│   └── f (Float)
│       ├── e - Debug float expression
│       ├── f - Debug float frames
│       ├── s - Debug float sessions
│       ├── S - Debug float scopes
│       └── t - Debug float threads
├── D (Dev)
│   ├── m - Snacks metrics
│   ├── r - Snacks run lua
│   └── s - Snacks size
├── e (Explorer)
│   ├── e - Files (mini.files)
│   └── f - Files in current folder
├── f (Find)
│   ├── c - Find config file
│   ├── g - Find git files
│   ├── s - Find smart (recent + fuzzy)
│   ├── p - Find projects
│   ├── r - Find recent files
│   ├── t - Find all todos (current file)
│   └── T - Find core todos (current file)
├── g (Git)
│   └── h (GitHub)
│       ├── i - GitHub Issues (open)
│       ├── I - GitHub Issues (all)
│       ├── p - GitHub Pull Requests (open)
│       └── P - GitHub Pull Requests (all)
├── j (Jujutsu)
│   ├── a - View line-by-line history (jj annotate)
│   ├── A - Abandon change (jj abandon)
│   ├── b (Bookmark)
│   │   ├── c - JJ bookmark create
│   │   ├── d - JJ bookmark delete
│   │   └── m - JJ bookmark move
│   ├── B - JJ open in browser
│   ├── d - JJ diff current buffer
│   ├── D - Edit change description (jj describe)
│   ├── e - Edit a specific change (jj edit)
│   ├── f - Fetch remote updates (jj fetch)
│   ├── l - View full change log
│   ├── L - View change log
│   ├── n - New change (jj new)
│   ├── N - Insert new change before current
│   ├── r - Rebase (jj rebase)
│   ├── R - Redo (jj redo)
│   ├── s - Working copy status (jj status)
│   ├── S - Squash change (jj squash)
│   ├── U - Undo (jj undo)
│   ├── p (Push / PR)
│   │   ├── l - JJ open PR (list available bookmarks)
│   │   ├── p - Push to remote (jj push)
│   │   └── r - JJ open PR from bookmark in current revision or parent
│   └── t (Tag)
│       ├── d - JJ tag delete
│       ├── p - JJ tag push
│       └── s - JJ tag set
├── l (LSP)
│   ├── a - LSP code action
│   ├── d - LSP diagnostics (float)
│   ├── f - Format buffer or selection (conform.nvim)
│   ├── i - LSP implementation
│   ├── m - Toggle between single-line and multiline layouts (mini.splitjoin)
│   ├── n - LSP rename
│   ├── N - Generate docstring
│   ├── r - LSP references
│   ├── R - LSP restart
│   ├── t - LSP type definition
│   ├── v - Virtual Env (Python only)
│   └── x - LSP codelens
├── n (Notification)
│   ├── m - Messages
│   └── n - Notification history
├── o - Outline
├── P (Pack)
│   ├── s - Pack status
│   ├── u - Pack update
│   └── U - Pack update (no confirmation)
├── s (Search)
│   ├── b - Search buffers
│   ├── c - Search commands
│   ├── d - Search diagnostics (current buffer)
│   ├── D - Search diagnostics (all)
│   ├── h - Search help pages
│   ├── H - Search highlights
│   ├── i - Search icons
│   ├── I - Search incoming calls
│   ├── j - Search jj changed files
│   ├── J - Search jumps
│   ├── k - Search keymaps
│   ├── l - Search LSP info
│   ├── L - Search locations (loclist)
│   ├── m - Search marks
│   ├── M - Search man pages
│   ├── O - Search outgoing calls
│   ├── p - Search spelling
│   ├── P - Search pickers
│   ├── r - Search resume
│   ├── s - Search LSP symbols
│   ├── S - Search LSP symbols in workspace
│   ├── t - Search all todos
│   ├── T - Search core todos
│   ├── u - Search undotree
│   ├── v - Search clipboard history
│   ├── x - Search qflist
│   ├── " - Search registers
│   ├── . - Search scratch
│   ├── / - Search history
│   └── : - Search command history
├── t (Tab/Terminal)
│   ├── d - Tab delete
│   ├── f - Terminal float
│   ├── n - Tab new
│   ├── r - Tab rename
│   ├── s - Tab split
│   ├── t - Terminal bottom
│   ├── v - Terminal split
│   └── z - Tab zoxide (tcd)
├── u (UI)
│   ├── a - Toggle animate
│   ├── b - Toggle background
│   ├── c - Select colorschemes
│   ├── C - Toggle CSV view
│   ├── d - Toggle diagnostics
│   ├── D - Toggle dim
│   ├── h - Toggle inlay hints
│   ├── i - Toggle indent
│   ├── l - Toggle relative number
│   ├── L - Toggle number
│   ├── m - Markdown preview (Rex pane)
│   ├── n - Dismiss notifications
│   ├── r - UI redraw
│   ├── R - UI redraw (also clears multicursor ghosts)
│   ├── s - Toggle screenkey
│   ├── S - Toggle smooth scroll
│   ├── t - Toggle treesitter
│   ├── w - Toggle wrap
│   ├── W - Toggle same-word highlights
│   ├── z - Toggle zoom
│   └── Z - Toggle zen
├── v - Copy file/selection reference
├── w - Window commands (<C-w> prefix)
├── y - Yazi file manager
├── z - Zoxide
├── . - Scratch
└── / (Grep)
    ├── b - Grep buffers
    ├── l - Search text lines in current buffer
    ├── w - Grep word
    └── / - Grep
```

</details>

### Other Keymaps

**Motion & Navigation**

- `jk` - Exit insert mode
- `j` / `k` - Move by screen line; `gj` / `gk` - Move by buffer line
- `Ctrl+Arrow` - Resize the current split
- `xx` - Flash jump
- `X` - Flash treesitter search
- `xw` / `xr` - Flash jump to word under cursor / resume last search
- `xh` / `xl` - Flash jump to word start / word end
- `xj` / `xk` - Flash jump to a line below / above
- `r` / `R` (operator-pending) - Remote Flash / Tree-sitter search (`R` also works in Visual mode)
- `Ctrl+s` (command-line mode) - Toggle Flash search
- `;` / `,` - Repeat the last Tree-sitter move forward/backward
- `Shift+h` / `Shift+l` - Previous/next buffer
- `Ctrl+h` / `Ctrl+j` / `Ctrl+k` / `Ctrl+l` - Move to the Neovim window on the left, below, above, or on the right, respectively (also works across Rex panes).
- `gh` / `gH` - Next / previous hunk
- `]H` / `[H` - Last / first hunk
- `gp` - Preview the hunk under the cursor

**Text Objects & Editing**

- `ciq` / `daB` - Change inside quotes / delete the buffer contents (see `plugin/mini_ai.lua` and `plugin/nvim_treesitter_textobjects.lua`)
- `saiw"`, `sr'"`, `sd'` - Surround operations (see `plugin/mini_surround.lua`)
- `E` / `B` - Go to end/beginning of line
- `w` / `e` / `b` / `ge` - Subword-aware word motions (see `plugin/nvim_spider.lua`)
- `ga` / `gr` - Apply / reset hunk (in a jj repo, `ga` squashes the hunk or visual selection into `@-`, see `plugin/mini_diff.lua`)
- `]e` / `[e` - cxRefine next / previous suggestion
- `<leader>vf` - Copy the current file's `@path` reference in Normal mode; copy a
  ranged reference in Visual mode, e.g. `@path :L146:C7-L148:C9`.
- `<leader>vb` - Copy all listed buffer paths, one per line. In Visual mode, only
  the current buffer's reference includes the selected line/column range.
- `<b` / `>b` - Move current buffer left/right in the tabline (accepts a count)
- `zh` / `zl` / `zH` / `zL` - Enter horizontal scroll mode; keep pressing
  `h`/`l` (or `H`/`L`) to scroll, any other key exits

**Search & Replace**

- `<localleader>r` (`\r` by default, normal mode) - Project-wide search and replace (see `plugin/grug_far_nvim.lua`)

**Filetypes**

- CSV: table view starts automatically. Large files use sampled column widths.
  Use `:CsvViewToggle` (or `<leader>uC`) to toggle the view and `Tab` / `Shift+Tab` to move between fields.
- Markdown: Markview renders an inline hybrid preview; `<leader>um` opens a
  rendered preview of the current file in a Rex pane, and a second press closes
  it (needs Rex and the Markdown Preview Rex plugin)
- Column guide: `ftplugin/` sets `colorcolumn` per filetype (e.g. Python 79, Lua 120, Rust 100, TeX 80)

**AI Suggestions**

- `Ctrl+y` / `Ctrl+w` - Accept the entire suggestion / only the next word
- `Esc` - Dismiss Copilot suggestion

**Terminal**

- `Ctrl+/` - Open terminal

### VSCode Keymaps

<details>
<summary> Click this </summary>

```text
<leader>
├── <Space> / ff (Files) - Quick open file
├── a - Toggle activity bar
├── aa - Toggle auxiliary bar
├── b (Buffer)
│   ├── d - Close buffer
│   ├── o - Close other buffers
│   ├── a - Close all buffers
│   ├── l - Close buffers to the left
│   ├── r - Close buffers to the right
│   ├── < - Move buffer left
│   └── > - Move buffer right
├── e - Toggle sidebar
├── l (LSP)
│   ├── f - Format document (normal) / format selection (visual)
│   └── n - Rename symbol
├── o (Outline)
│   ├── o - Focus outline
│   └── v - Toggle outline visibility
└── u (UI)
    └── z - Toggle zen mode
```

**Motion & Navigation**

- `xx` - Flash jump
- `X` - Flash treesitter search
- `xw` / `xr` - Flash jump to word under cursor / resume last search
- `xh` / `xl` - Flash jump to word start / word end
- `xj` / `xk` - Flash jump to a line below / above
- `Shift+h` - Previous buffer
- `Shift+l` - Next buffer
- `Ctrl+h` / `Ctrl+l` - Navigate windows left/right (also wired in VSCode keybindings)
- `Ctrl+o` / `Ctrl+i` - Navigate back/forward in jump history
- `za` - Toggle fold

**Editing**

- `u` / `Ctrl+r` - Undo/redo
- `Ctrl+d` / `Ctrl+u` - Move down/up 5 screen lines
- `Ctrl+y` - Accept inline suggestion (VSCode native)
- `Tab` - Accept a next edit suggestion when visible (VSCode native)

**Text Objects**

- `ciq` / `daB` - Change inside quotes / delete the buffer contents
- `saiw"`, `sr'"`, `sd'` - Surround operations

**Jupyter Notebook Cell Operations**

- `l` - Edit current cell
- `c` - Convert Markdown cell to code cell
- `y` - Copy cell
- `p` - Paste cell
- `Ctrl+Backspace` - Clear all cell outputs
- `Alt+Backspace` - Clear current cell outputs
- `Ctrl+j Ctrl+k` - Exit cell edit mode, or expand/collapse cell input depending on context
- `Ctrl+Shift+Alt+C` - Collapse all cell inputs
- `Shift+Alt+Backspace` - Restart kernel
- `Alt+h` / `Alt+l` - Fold/unfold notebook cell

**Terminal**

- `Ctrl+/` - Toggle built-in terminal
- `Ctrl+Shift+=` - Toggle maximized panel
- `Ctrl+Backtick` - Open the external terminal when the integrated terminal isn't focused

</details>

## Contribution

Feel free to open an [issue](https://github.com/RicardoRyn/nvim/issues) or submit a [PR](https://github.com/RicardoRyn/nvim/pulls) if you have suggestions.

## License

[MITNC-1.1](LICENSE)
