# Markdown Preview in a Rex Pane

## Problem Statement

Reading a Markdown file in the terminal shows its source, not the rendered document. The user already has
in-buffer rendering for small things, but for a long document they want the real layout: headings, tables,
math, Mermaid diagrams, code highlighting, images. A separate macOS app can render it, but it opens another
window and cannot sit next to the editor.

Rex (the terminal multiplexer the user works in) has a plugin, shipped by the Markdown Preview project,
that renders a Markdown file as a pane using the same native renderer as the macOS app. Nothing in the
user's Neovim configuration connects to it: the key that used to open a browser preview is free, and the
user has to type a long `rex block new … '{"path":"…"}'` command by hand, which does not follow the file
they are reading and cannot be closed from the editor.

## Solution

A small Neovim module gives the user one key, in Markdown buffers only, that toggles a Rex pane showing the
current file, rendered by the Markdown Preview plugin. One press opens the preview in a split to the right
of the editor pane and leaves the cursor in Neovim; a second press on the same file closes it. Switching to
another Markdown file and pressing the key opens another preview for that file.

The preview always shows what is on disk, never unsaved buffer text, and refreshes by itself when the file
is saved.

## User Stories

1. As a Neovim user reading Markdown, I want one key to open a rendered preview of the current file, so that I do not have to type a long `rex` command.
2. As a Neovim user, I want the preview to open in a Rex pane next to my editor pane, so that I can read the source and the rendered document side by side.
3. As a Neovim user, I want the cursor to stay in Neovim after opening a preview, so that I can keep editing without switching back.
4. As a Neovim user, I want pressing the same key again on the same file to close its preview, so that I can dismiss it without touching the mouse or the pane.
5. As a Neovim user with several Markdown files open, I want pressing the key in another Markdown file to open a second preview, so that I can compare or read two documents.
6. As a Neovim user with several Markdown files open, I want the toggle to affect only the current file's preview, so that closing one preview does not close the others.
7. As a Neovim user, I want the key to exist only in Markdown buffers, so that it does not shadow anything elsewhere.
8. As a Neovim user, I want a clear message when the buffer has no file on disk, so that I understand why nothing opened.
9. As a Neovim user, I want a clear message when Neovim is not running inside Rex, so that I know the feature needs a Rex pane.
10. As a Neovim user, I want a clear message when the `rex` command cannot be found, so that I can fix my setup.
11. As a Neovim user, I want any failure from `rex` to be shown with its own error text, so that I can see what Rex complained about.
12. As a Neovim user, I want all messages from this feature to carry one title, so that I can tell them apart from other notifications.
13. As a Neovim user, I want pressing the key to never freeze the editor, so that a slow Rex server does not block my typing.
14. As a Neovim user, I want the preview to show the file as saved, so that the feature never writes to my files behind my back.
15. As a Neovim user, I want the preview to update by itself when I save, so that I do not have to reopen it.
16. As a Neovim user, I want the preview to render tables, math, Mermaid diagrams, code blocks, images, footnotes and alerts like the macOS app does, so that I can trust what I read.
17. As a Neovim user, I want the preview's colors to follow my terminal theme, so that it looks like part of my setup.
18. As a Neovim user, I want to change the split direction, split ratio and focus behavior in one place, so that I can tune the layout without reading the code.
19. As a Neovim user, I want the code comments in English, so that the module matches the rest of the configuration.

## Implementation Decisions

- The feature is a directory module under the shared utilities, split into three files: a configuration
  module holding the user-tunable options, a Rex adapter that owns everything about talking to the `rex`
  command line, and an entry module that exposes a single public function, `toggle`. The key mapping lives
  in a Markdown filetype plugin file and only calls that function. No user command is registered and no
  startup plugin file is added.
- The key mapping is buffer-local, so it exists only in Markdown buffers, and it is skipped under VS Code
  like the other filetype plugin files in the configuration.
- Toggle semantics are per file: a preview pane is identified by the block's flavor together with a label
  equal to the file's absolute path. If a live block with that flavor and label exists in the session, the
  toggle closes it; otherwise it creates a new split. Other files' previews are never touched.
- The Rex block label is limited to 128 characters; a longer path uses a short hash of the path as the
  label instead, so that toggling still identifies the right pane.
- The new pane is created beside the caller's block: the anchor defaults to the block Rex names in the
  environment of the terminal Neovim runs in, and falls back to Rex's focused block. Split direction,
  split ratio and focus come from the configuration module and default to "right", 50 percent, and
  "keep focus in Neovim".
- The `rex` executable is resolved at call time: the one on `PATH` first, otherwise the command line tool
  that ships with the installed Rex server under Application Support. The helper bundled inside the app
  bundle is deliberately not used, because it can be an older version than the running server.
- The block list is requested with an explicit session, taken from the block or session Rex exports in the
  environment. `rex block ls --json` requires exactly one session and does not derive it from the session
  environment variable, so relying on the default fails whenever more than one session exists.
- All Rex calls run inside a `vim.async` task and use `vim.system` awaited through a callback, with a
  five-second timeout per call, so the key never blocks the editor. The flow is linear: list blocks, find
  the preview, close it or create it.
- Before any Rex call the toggle validates, in order, that the current buffer is a file buffer with a path,
  that Neovim runs inside Rex (any of the block, session, server environment variables, or the terminal
  program name), that the file exists on disk, and that a `rex` executable was found. Each failure stops
  with its own message.
- All messages go through one notification helper that sets the title "markdown_preview"; failures from
  `rex` are shown at error level with the command's own error text.
- The feature never writes the buffer. The preview shows the saved file, and the plugin's own file watcher
  refreshes the pane when the file is saved.
- Code comments are in English.

## Testing Decisions

- A good test asserts external behavior at the process boundary: which `rex` invocations a toggle
  produces and what the toggle notifies on. Tests do not assert on internal helper calls or on
  intermediate state.
- The single seam on the Neovim side is the `rex` executable itself. Because the adapter prefers `rex` from
  `PATH`, a test can put a fake `rex` script first on `PATH` that records its arguments and answers with
  canned JSON, then drive `toggle` in headless Neovim. This covers, without a live Rex session:
  - list is requested with JSON output and an explicit session;
  - a block with the page flavor and the current file's label leads to a close of that block and no create;
  - no such block leads to a create with the configured split, ratio, focus, label and path options;
  - a non-zero exit from `rex` leads to an error notification carrying its error text;
  - a buffer without a path, a Neovim outside Rex, and a missing `rex` each lead to a notification and no
    `rex` invocation.
- Modules to test: the public toggle and the Rex adapter's argument construction.
- Prior art: this configuration has no test harness and no existing tests. The closest prior art is the
  Markdown Preview repository itself, whose plugin tests play the part of Rex over the plugin protocol and
  whose Lua entry file has a small test.
- Verification that cannot be automated here stays manual: in a live Rex session, open a preview with the
  key, confirm the pane appears and shows the rendered file, press the key again and confirm the pane
  closes. This was done for the toggle.

## Out of Scope

- Synchronizing scroll position between Neovim and the preview. The plugin exposes no way to read or set
  its scroll position, and a key-driven approximation drifts.
- Writing unsaved buffer content, whether to the file or to a temporary copy.
- Remembering scroll position per file across toggles.
- A user command such as `:MarkdownPreview`; only the key mapping exists.
- Opening the macOS Markdown Preview app instead of a Rex pane, and any fallback to a browser preview.
- Limiting the number of previews per file or per session beyond the per-file toggle.
- Non-macOS systems and Rex versions older than 1.1.

## Further Notes

- Requirements found on this machine: macOS 15 or later, Rex Server 1.1 (here 1.1.0-preview.5, API revision
  77), and the Markdown Preview Rex plugin installed under the Rex configuration directory. The plugin's
  protocol was reverse-engineered from that preview build, so a Rex upgrade can break the plugin and with
  it this feature.
- The plugin's user interface is English only.
- The Neovim module was verified end to end against a live Rex session: a toggle created a block with the
  page flavor and the file's absolute path as label, and a second toggle removed it.
