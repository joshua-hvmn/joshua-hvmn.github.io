+++
title = "peeksheet.nvim"
description = "Your own cheatsheet and your keymaps, in a floating Neovim window you can edit."
weight = 60
lane = 3
next = "Signed releases"
still = "0:07"
demo_note = "Neovim with a small config, pressing `<leader>h`."
+++

One window with the notes you write for yourself and, under them, the keymaps it finds in your config.

```lua
return {
  'joshua-hvmn/peeksheet.nvim',
  cmd = 'Peeksheet',
  keys = { { '<leader>h', '<cmd>Peeksheet<CR>', desc = 'Open Peeksheet' } },
  opts = {},
}
```

## What it does

- **Your notes, in Markdown.** They live in one file next to your config.
- **Finds your keymaps.** They're grouped by prefix, with the descriptions you gave them.
- **Edits both from the window.** Press `e` on a note to change it, or on a keymap to remap it.
- **Searches.** Press `/` and type.

## What's next

Improved keymap detection, a Makefile, and CI/CD with releases signed by [gh-release-key](/projects/gh-release-key/).
