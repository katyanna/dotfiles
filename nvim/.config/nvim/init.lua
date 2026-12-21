------------------- Helpers ---------------------
-- For more information :h lua-vim-options
local autocmd = vim.api.nvim_create_autocmd
local augroup = vim.api.nvim_create_augroup
local cmd = vim.cmd -- Behaves like :cmd('<something>')
local execute = vim.api.nvim_command
local fn = vim.fn
local opt = vim.opt -- Behaves like :set

-- disable netrw at the very start of your init.lua (strongly advised)
-- for nvim tree
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1


-------------------- Plugins ---------------------
-- Bootstrap lazy.nvim (https://github.com/folke/lazy.nvim)
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    'git', 'clone', '--filter=blob:none', '--branch=stable',
    'https://github.com/folke/lazy.nvim.git', lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({ { 'Failed to clone lazy.nvim:\n', 'ErrorMsg' }, { out, 'WarningMsg' } }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Required by colorizer/catppuccin, which load during lazy.setup
opt.termguicolors = true

require('lazy').setup('user.plugins', {
  checker = { enabled = false },
  change_detection = { notify = false },
})


-------------------- Options ---------------------
opt.spell = false
opt.termguicolors = true -- Enable 24-bit RGB colors
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.autoread = true    -- Reload files changed outside vim
opt.showmode = true    -- Show current mode down the bottom
opt.visualbell = false -- 'true' for no sounds
opt.lazyredraw = false -- 'true' for http://eduncan911.com/software/fix-slow-scrolling-in-vim-and-neovim.html
opt.splitbelow = true  -- Horizontal split below current.
opt.splitright = true  -- Vertical split to right of current.
opt.wrap = false       -- Don't wrap lines
opt.linebreak = true   -- Wrap lines at convenient points"
opt.scrolloff = 8      -- Start scrolling when we're 8 lines away from margins
opt.sidescrolloff = 15
opt.sidescroll = 1
opt.signcolumn = 'yes' -- not sure what it is

-- Turn Off Swap Files
opt.swapfile = false
opt.backup = false
opt.wb = false

-- Indentation
opt.autoindent = true
opt.smartindent = true
opt.expandtab = true
opt.tabstop = 2 -- TODO: Need in comparison to shiftwidth
opt.softtabstop = 2
opt.shiftround = true
opt.smarttab = true
opt.shiftwidth = 2

-- Completion
opt.wildmenu = true -- Enable ctrl-n and ctrl-p to scroll through matches
opt.wildmode = 'list:longest'

-- :help completeopt
-- menuone: popup even when there's only one match
-- noinsert: Do not insert text until a selection is made
-- noselect: Do not select, force user to select one from the menu
opt.completeopt = { 'menuone', 'noinsert', 'noselect' }

opt.wildignore:append { '*.png', '*.jpg', '*.gif' }
opt.wildignore:append { '*DS_Store*' }
opt.wildignore:append { '*vim/backups*' }
opt.wildignore:append { '.tags' }
opt.wildignore:append { 'log/**' }
opt.wildignore:append { 'tmp/**' }
opt.wildignore:append { '*.o', '*.obj', '*~' }

-------------------- Command ---------------------
-- Persistent Undo
-- Keep undo history across sessions, by storing in file.
cmd([[ silent !mkdir ~/.nvim/backups > /dev/null 2>&1 ]])
opt.undofile = true
opt.undodir = os.getenv 'HOME' .. '/.nvim/backups'

-- Automatically rebalance windows on vim resize
autocmd('VimResized', { pattern = '*', command = ':wincmd =' })

-- https://github.com/neovim/nvim-lspconfig/wiki/UI-Customization#customizing-how-diagnostics-are-displayed
local signs = { Error = "", Warn = "", Hint = "", Info = "" }
for type, icon in pairs(signs) do
  local hl = "DiagnosticSign" .. type
  vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
end

vim.diagnostic.config({
  virtual_text = {
    prefix = '●',        -- Could be '■', '▎', 'x'
    source = "always",     -- Or "if_many"
  },
  float = {
    source = "always",     -- Or "if_many"
  },
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = false,
})

-- setup must be called before loading
vim.cmd.colorscheme "catppuccin"
