# Adding a plugin

Plugins are installed by Neovim's built-in plugin manager (`:help vim.pack`).
`lua/pack.lua` adds lazy-loading on top. Drop a file in `lua/plugins/`:

```lua lua/plugins/example.lua
return {
  'owner/repo',
  version = vim.version.range '1', -- or a branch/tag/commit; omit for default branch
  deps = { 'nvim-lua/plenary.nvim' },
  event = { 'BufReadPre', 'BufNewFile' }, -- or 'VeryLazy', ft = ..., cmd = ..., keys = ...
  config = function() require('example').setup {} end,
}
```

No trigger means the plugin loads at startup. Restart Neovim (`ZR`) to install.

- `:packupdate` (`<leader>pu`) — review and apply updates. `:packupdate!` skips review.
- `:packdel ++all` (`<leader>pc`) — delete plugins no longer listed in `lua/plugins/`.
- Versions are pinned in `nvim-pack-lock.json`. Commit it.

# Language tools (Mason)

Install a tool with `:MasonInstall <name>` (`<leader>pm` opens Mason).

## LSP servers

Servers installed through Mason are enabled automatically (mason-lspconfig).
Servers installed elsewhere are listed in `lua/plugins/lspconfig.lua`.
Override settings in `after/lsp/<server>.lua`, which returns a `vim.lsp.Config`:

```lua after/lsp/rust_analyzer.lua
return {
  settings = { ['rust-analyzer'] = { check = { command = 'clippy' } } },
}
```

Inspect with `:checkhealth vim.lsp`, manage with `:lsp enable|disable|restart|stop`.

## AI inline completion

Built-in `vim.lsp.inline_completion` with GitHub Copilot:
`:MasonInstall copilot-language-server`, restart, then `:LspCopilotSignIn`.
`<A-l>` accepts, `<A-]>` / `<A-[>` cycle suggestions.

## Linters

Add the linter to `linters_by_ft` in `lua/plugins/lint.lua`:

```lua
lint.linters_by_ft = { python = { 'ruff' } }
```

## Formatters

Add the formatter to `formatters_by_ft` in `lua/plugins/conform.lua`:

```lua
formatters_by_ft = { python = { 'isort', 'pyink' } }
```

# Built-in features used instead of plugins (Neovim 0.13)

- Multiple cursors: vim-visual-multi with its default keys. Neovim's built-in
  `Q` multicursor also exists, so `Q` no longer replays a macro: use `@@`.
- `ZR` / `:restart` restarts Neovim and restores the session.
- `nvim .` / `:edit <dir>` opens a native directory buffer (`:help dir`).
- Folding: LSP folds with treesitter fallback, `h`/`l` close/open folds at line start.
- ui2 message UI: no "Press ENTER" prompts; `:messages` opens a pager.
