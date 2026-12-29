# flash_nvim

**This module is inspired by [flash-any.nvim](https://github.com/dirichy/flash-any.nvim) and [flash-any-pinyin.nvim](https://github.com/dirichy/flash-any-pinyin.nvim).**

Pinyin jump for [flash.nvim](https://github.com/folke/flash.nvim). Type `nihao` or `nh`
to label 你好, then press the label to jump. Plain ASCII and directly typed Chinese
still match literally.

`require("utils.flash_nvim").jump()` is a thin wrapper around `require("flash").jump()`
that swaps in `matcher.lua`; all other flash options and keymaps are untouched.

## Data license

`pinyin.tsv` is copied verbatim from
[dirichy/flash-any-pinyin.nvim](https://github.com/dirichy/flash-any-pinyin.nvim)
(`lua/flash-any/tables/pinyin.tsv`), which generates it from
[iDvel/rime-ice](https://github.com/iDvel/rime-ice/tree/99662ba01e3affa6a0f009174ca530b887bac3b6)
at commit `99662ba01e3affa6a0f009174ca530b887bac3b6`, merging `cn_dicts/8105.dict.yaml`
and `cn_dicts/41448.dict.yaml`.

The table is **GPL-3.0**, not covered by this config's MITNC-1.1 license. See
[`rime-ice-GPL-3.0.txt`](rime-ice-GPL-3.0.txt). Upstream also credits Wiktionary, BLCU character frequencies,
Unicode Unihan and pinyin-data. The Lua code here is original and stays MITNC-1.1.
