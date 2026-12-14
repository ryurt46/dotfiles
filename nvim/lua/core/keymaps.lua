local map = vim.api.nvim_set_keymap
local opts = { noremap = true, silent = true }

vim.keymap.set('v', '<leader>cf', function()
  local start_pos = vim.api.nvim_buf_get_mark(0, '<')
  local end_pos = vim.api.nvim_buf_get_mark(0, '>')

  vim.lsp.buf.format {
    range = {
      start = { start_pos[1], start_pos[2] },
      ['end'] = { end_pos[1], end_pos[2] },
    },
  }
end, { desc = 'Format selection' })

-- Move line up and down
map('n', '<A-j>', ':m .+1<CR>==', opts)
map('n', '<A-k>', ':m .-2<CR>==', opts)
map('v', '<A-j>', ":m '>+1<CR>gv=gv", opts)
map('v', '<A-k>', ":m '<-2<CR>gv=gv", opts)
map('n', '<A-Down>', ':m .+1<CR>==', opts)
map('n', '<A-Up>', ':m .-2<CR>==', opts)
map('v', '<A-Down>', ":m '>+1<CR>gv=gv", opts)
map('v', '<A-Up>', ":m '<-2<CR>gv=gv", opts)

-- GitSigns
map('n', '<A-å>', ':Gitsigns toggle_current_line_blame<CR>', opts)
map('n', '<A-ä>', ':Gitsigns blame<CR>', opts)
map('n', '<A-ö>', ':Gitsigns preview_hunk_inline<CR>', opts)

-- Buffer navigation
map('n', '<A-.>', ':BufferNext<CR>', opts)
map('n', '<A-,>', ':BufferPrevious<CR>', opts)
map('n', '<A-m>', ':BufferClose<CR>', opts)
map('n', '<M-d>', ':BufferClose<CR>', opts)

-- Toggle barbar visibility
map('n', '<A-->', ':lua vim.opt.showtabline = (vim.opt.showtabline:get() == 2 and 0 or 2)<CR>', opts)

-- Diagnostics toggle
local diagnostics_hidden = false
local function toggle_diagnostics()
  diagnostics_hidden = not diagnostics_hidden
  if diagnostics_hidden then
    vim.diagnostic.hide()
  else
    vim.diagnostic.show()
  end
end

-- Keymaps
vim.keymap.set('n', '<F3>', toggle_diagnostics, { desc = 'Toggle diagnostics' })
vim.keymap.set('n', '<A-F3>', toggle_diagnostics, { desc = 'Toggle diagnostics (AltGr)' })
map('n', '<F2>', ':lua vim.diagnostic.goto_prev()<CR>', opts)
map('n', '<leader>q', ':lua vim.diagnostic.setloclist()<CR>', opts)
map('n', '<leader>e', ':lua vim.diagnostic.open_float()<CR>', opts)

-- Terminal exit
map('t', '<Esc><Esc>', '<C-\\><C-n>', opts)

-- Split navigation
map('n', '<C-h>', '<C-w><C-h>', opts)
map('n', '<C-l>', '<C-w><C-l>', opts)
map('n', '<C-j>', '<C-w><C-j>', opts)
map('n', '<C-k>', '<C-w><C-k>', opts)

-- C++ helpers
map('n', '<leader>ch', ':SwitchSourceAndHeader<CR>', opts)
map('n', '<leader>ci', ':ImplementInSource<CR>', opts)
map('n', '<leader>co', ':ImplementOutOfClass<CR>', opts)
map('n', '<leader>gh', ':GotoHeaderFile<CR>', opts)
map('v', '<leader>ci', ':lua require("cppassist").ImplementInSourceInVisualMode()<CR>', opts)

-- Clear highlights on search
map('n', '<Esc>', ':nohlsearch<CR>', opts)

-- NvimTree toggle
map('n', '<C-n>', ':NvimTreeToggle<CR>', opts)

-- Move selected text up/down in visual mode
map('x', 'J', ":move '>+1<CR>gv=gv", opts)
map('x', 'K', ":move '<-2<CR>gv=gv", opts)

-- GitSigns buffer-local keymaps
vim.api.nvim_create_autocmd('BufReadPost', {
  callback = function()
    local bufnr = vim.api.nvim_get_current_buf()
    local gs = require 'gitsigns'

    local function bmap(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
    end

    -- Navigation
    bmap('n', ']c', function()
      if vim.wo.diff then
        vim.cmd 'normal! ]c'
      else
        gs.nav_hunk 'next'
      end
    end, 'Jump to next git change')

    bmap('n', '[c', function()
      if vim.wo.diff then
        vim.cmd 'normal! [c'
      else
        gs.nav_hunk 'prev'
      end
    end, 'Jump to previous git change')

    -- Actions (visual mode)
    bmap('v', '<leader>hs', function()
      gs.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end, 'Git stage hunk')

    bmap('v', '<leader>hr', function()
      gs.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
    end, 'Git reset hunk')

    -- Actions (normal mode)
    bmap('n', '<leader>hs', gs.stage_hunk, 'Git stage hunk')
    bmap('n', '<leader>hr', gs.reset_hunk, 'Git reset hunk')
    bmap('n', '<leader>hS', gs.stage_buffer, 'Git stage buffer')
    bmap('n', '<leader>hu', gs.undo_stage_hunk, 'Git undo stage hunk')
    bmap('n', '<leader>hR', gs.reset_buffer, 'Git reset buffer')
    bmap('n', '<leader>hp', gs.preview_hunk, 'Git preview hunk')
    bmap('n', '<leader>hb', gs.blame_line, 'Git blame line')
    bmap('n', '<leader>hd', gs.diffthis, 'Git diff against index')
    bmap('n', '<leader>hD', function()
      gs.diffthis '@'
    end, 'Git diff against last commit')

    -- Toggles
    bmap('n', '<leader>tb', gs.toggle_current_line_blame, 'Toggle git blame line')
    bmap('n', '<leader>tD', gs.toggle_deleted, 'Toggle git show deleted')
  end,
})

-- DAP keymaps
-- map('n', '<F4>', ":lua require('dapui').toggle()<CR>", opts)
-- map('n', '<F5>', ":lua require'dap'.continue()<CR>", opts)
-- map('n', '<F7>', ":lua require'dap'.step_over()<CR>", opts)
-- map('n', '<F8>', ":lua require'dap'.step_into()<CR>", opts)
-- map('n', '<F9>', ":lua require'dap'.step_out()<CR>", opts)
-- map('n', '<leader>b', ":lua require'dap'.toggle_breakpoint()<CR>", opts)
-- map('n', '<leader>B', ':lua require\'dap\'.set_breakpoint(vim.fn.input("Breakpoint condition: "))<CR>', opts)
-- map('n', '<leader>dr', ":lua require'dap'.repl.open()<CR>", opts)
-- map('n', '<leader>dl', ":lua require'dap'.run_last()<CR>", opts)

-- LSP general keymaps
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('user-lsp-attach', { clear = true }),
  callback = function(event)
    local buf = event.buf
    local nmap = function(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buffer = buf, desc = 'LSP: ' .. desc })
    end

    nmap('gd', vim.lsp.buf.definition, '[G]oto [D]efinition')
    nmap('K', vim.lsp.buf.hover, 'Hover Documentation')
    nmap('gr', function()
      require('fzf-lua').lsp_references()
    end, 'Goto References')
    nmap('gI', function()
      require('fzf-lua').lsp_implementations()
    end, 'Goto Implementation')
    nmap('<leader>D', function()
      require('fzf-lua').lsp_typedefs()
    end, 'Type Definition')
    nmap('<leader>ds', function()
      require('fzf-lua').lsp_document_symbols()
    end, 'Document Symbols')
    nmap('<leader>ws', function()
      require('fzf-lua').lsp_live_workspace_symbols()
    end, 'Workspace Symbols')
    nmap('<leader>rn', vim.lsp.buf.rename, 'Rename')
    nmap('<leader>ca', vim.lsp.buf.code_action, 'Code Action')
    nmap('gD', vim.lsp.buf.declaration, 'Goto Declaration')

    -- Optional inlay hints toggle
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
      nmap('<leader>th', function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = buf })
      end, 'Toggle Inlay Hints')
    end
  end,
})

-- fzf-lua keymaps
local function fzf_map(lhs, rhs, desc)
  vim.keymap.set('n', lhs, function()
    local ok, fzf = pcall(require, 'fzf-lua')
    if ok then
      rhs(fzf)
    else
      vim.notify('fzf-lua not loaded', vim.log.levels.WARN)
    end
  end, { desc = desc })
end

fzf_map('<leader>sh', function(fzf)
  fzf.helptags()
end, '[S]earch [H]elp')

fzf_map('<leader>sk', function(fzf)
  fzf.keymaps()
end, '[S]earch [K]eymaps')

fzf_map('<leader>sf', function(fzf)
  fzf.files()
end, '[S]earch [F]iles')

fzf_map('<leader>ss', function(fzf)
  fzf.builtin()
end, '[S]earch [S]elect fzf-lua')

fzf_map('<leader>sw', function(fzf)
  fzf.grep_cword()
end, '[S]earch current [W]ord')

fzf_map('<leader>sg', function(fzf)
  fzf.live_grep()
end, '[S]earch by [G]rep')

fzf_map('<leader>sd', function(fzf)
  fzf.diagnostics_workspace()
end, '[S]earch [D]iagnostics')

fzf_map('<leader>sr', function(fzf)
  fzf.resume()
end, '[S]earch [R]esume')

fzf_map('<leader>s.', function(fzf)
  fzf.oldfiles()
end, '[S]earch Recent Files')

fzf_map('<leader>b', function(fzf)
  fzf.buffers()
end, 'Find existing buffers')

-- Fuzzy search in current buffer
fzf_map('<leader>/', function(fzf)
  fzf.blines()
end, '[/] Fuzzily search in current buffer')

-- Live grep in open files
fzf_map('<leader>s/', function(fzf)
  fzf.live_grep {
    rg_glob = true,
    -- Use the open-files-only option if supported by your fzf-lua version.
    -- Otherwise this performs a normal live grep across the project.
    grep_open_files = true,
    prompt = 'Live Grep in Open Files> ',
  }
end, '[S]earch [/] in Open Files')

-- Search Neovim config files
fzf_map('<leader>sn', function(fzf)
  fzf.files {
    cwd = vim.fn.stdpath 'config',
    prompt = 'Neovim config> ',
  }
end, '[S]earch [N]eovim files')

-- Copying
vim.keymap.set('n', '<localleader>yp', function()
  vim.fn.setreg('+', vim.fn.expand '%:p:.')
end, { desc = '[Y]ank [P]ath' })

vim.keymap.set('n', '<localleader>yd', function()
  vim.fn.setreg('+', vim.fn.expand '%:h')
end, { desc = '[Y]ank [D]irectory' })

vim.keymap.set('n', '<localleader>yf', function()
  vim.fn.setreg('+', vim.fn.expand '%:t:r')
end, { desc = '[Y]ank [F]ile name' })
