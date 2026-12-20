-- https://github.com/folke/snacks.nvim
-- Picker (was telescope), explorer (was neo-tree), terminal (was toggleterm),
-- bufdelete (was bufdelete.nvim), notifier, dashboard, scroll, indent.
return {
  'folke/snacks.nvim',
  priority = 800,
  config = function()
    require('snacks').setup {
      dashboard = {
        sections = {
          { section = 'header' },
          { icon = '\u{f11c} ', title = 'Keymaps', section = 'keys', indent = 2, padding = 1 },
          { icon = '\u{f15b} ', title = 'Recent Files', section = 'recent_files', indent = 2, padding = 1 },
          { icon = '\u{f07c} ', title = 'Projects', section = 'projects', indent = 2, padding = 1 },
        },
      },
      picker = {
        ui_select = true, -- vim.ui.select (also used by z=, :tselect, :recover in 0.13)
      },
      -- Native 0.13 `dir` buffers handle `nvim .` / `:edit <dir>`; explorer is the sidebar.
      -- Renames/moves in the explorer notify LSP servers (was nvim-lsp-file-operations).
      explorer = { replace_netrw = false },
      notifier = { enabled = true },
      input = { enabled = true },
      quickfile = { enabled = true },
      scroll = {
        enabled = true,
        animate = {
          duration = { step = 10, total = 100 },
          easing = 'linear',
        },
      },
      indent = {
        enabled = true,
        chunk = {
          enabled = true,
          char = {
            corner_top = '╭',
            corner_bottom = '╰',
            horizontal = '─',
            vertical = '│',
            arrow = '>',
          },
        },
      },
      terminal = {
        win = { position = 'float', border = 'rounded' },
      },
    }

    local map = vim.keymap.set
    local picker = Snacks.picker

    -- Search (same keys as the old telescope setup)
    map('n', '<leader>sh', picker.help, { desc = '[S]earch [H]elp' })
    map('n', '<leader>sk', picker.keymaps, { desc = '[S]earch [K]eymaps' })
    map('n', '<leader>sf', picker.files, { desc = '[S]earch [F]iles' })
    map('n', '<leader>ss', picker.pickers, { desc = '[S]earch [S]elect picker' })
    map({ 'n', 'x' }, '<leader>sw', picker.grep_word, { desc = '[S]earch current [W]ord' })
    map('n', '<leader>sg', picker.grep, { desc = '[S]earch by [G]rep' })
    map('n', '<leader>sd', picker.diagnostics, { desc = '[S]earch [D]iagnostics' })
    map('n', '<leader>sr', picker.resume, { desc = '[S]earch [R]esume' })
    map('n', '<leader>s.', picker.recent, { desc = '[S]earch Recent Files' })
    map('n', '<leader>sc', picker.commands, { desc = '[S]earch [C]ommands' })
    map('n', '<leader>st', function()
      require('pack').load 'todo-comments.nvim'
      picker.todo_comments()
    end, { desc = '[S]earch [T]odos' })
    map('n', '<leader><leader>', picker.buffers, { desc = '[ ] Find existing buffers' })
    map('n', '<leader>sb', picker.lines, { desc = '[S]earch current [B]uffer' })
    map('n', '<leader>s/', picker.grep_buffers, { desc = '[S]earch [/] in Open Files' })
    map('n', '<leader>sn', function() picker.files { cwd = vim.fn.stdpath 'config' } end, { desc = '[S]earch [N]eovim files' })

    -- Explorer / buffers / terminal / notifications
    map('n', '<leader>e', function() Snacks.explorer() end, { desc = 'File [E]xplorer' })
    map('n', '<leader>c', function() Snacks.bufdelete() end, { desc = '[C]lose buffer' })
    map({ 'n', 't' }, '<F7>', function() Snacks.terminal.toggle() end, { desc = 'Toggle terminal' })
    map('n', '<leader>tt', function() Snacks.terminal.open() end, { desc = 'New [T]erminal' })
    map('n', '<leader>sN', function() Snacks.notifier.show_history() end, { desc = '[S]earch [N]otifications' })

    -- LSP pickers (override the built-in gr* defaults with pickers)
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('user-snacks-lsp', { clear = true }),
      callback = function(event)
        local function lmap(lhs, fn, desc) map('n', lhs, fn, { buf = event.buf, desc = desc }) end
        lmap('gd', picker.lsp_definitions, '[G]oto [D]efinition')
        lmap('grd', picker.lsp_definitions, '[G]oto [D]efinition')
        lmap('grr', picker.lsp_references, '[G]oto [R]eferences')
        lmap('gri', picker.lsp_implementations, '[G]oto [I]mplementation')
        lmap('grt', picker.lsp_type_definitions, '[G]oto [T]ype Definition')
        lmap('gO', picker.lsp_symbols, 'Open Document Symbols')
        lmap('gW', picker.lsp_workspace_symbols, 'Open Workspace Symbols')
      end,
    })
  end,
}
