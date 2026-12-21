local M = {}

local function lua(cmd) return '<CMD>lua ' .. cmd .. '<CR>' end

local luasnip_mappings = {
  { '<C-K>', lua('require("luasnip").expand_or_jump()'), desc = 'Expand Snippet' },
  { '<C-E>', '<Plug>luasnip-next-choice', desc = 'Snippet Loop Options' },
  { '<C-S>', lua('require("luasnip.extras.select_choice")()'), desc = 'Snippet Select Options' },
}

function M.setup()
  local wk = require('which-key')
  local base = { noremap = true, silent = true }

  wk.add({
    base,
    mode = 'i',
    { '<C-C>', '<Esc>', desc = 'Esc' },
    luasnip_mappings,
  })

  wk.add({ base, mode = 's', luasnip_mappings })

  wk.add({
    base,
    mode = 'n',
    { '<Left>', '<CMD>echoe "Use h"<CR>', desc = 'Use h' },
    { '<Right>', '<CMD>echoe "Use l"<CR>', desc = 'Use l' },
    { '<Up>', '<CMD>echoe "Use k"<CR>', desc = 'Use k' },
    { '<Down>', '<CMD>echoe "Use j"<CR>', desc = 'Use j' },

    { '<Leader>p', '<CMD>NvimTreeToggle<CR>', desc = 'Open Nvim Tree' },
    { '<Leader>f', group = 'find' },
    { '<Leader>ff', lua('require("telescope.builtin").find_files({ hidden = true })'), desc = 'Find Files' },
    { '<Leader>fd', lua('require("user.telescope").dotfiles()'), desc = 'Find Dotfiles' },
    { '<Leader>fg', lua('require("telescope.builtin").live_grep()'), desc = 'Live Grep' },
    { '<Leader>fb', lua('require("telescope.builtin").buffers()'), desc = 'Find Buffers' },
    { '<Leader>fn', lua('require("telescope.builtin").help_tags()'), desc = 'Find Help Tags' },
    { '<Leader>ca', lua('vim.lsp.buf.code_action()'), desc = '[LSP] Code Actions' },
    { '<Leader>di', lua('require("telescope.builtin").diagnostics()'), desc = 'Diagnostics' },
    { '<Leader>sb', '<CMD>Outline<CR>', desc = 'LSP Symbols' },

    { 'g', group = 'lsp' },
    { 'gD', lua('vim.lsp.buf.declaration()'), desc = 'Go to Declaration' },
    { 'gd', lua('vim.lsp.buf.definition()'), desc = 'Go to Definition' },
    { 'gi', lua('vim.lsp.buf.implementation()'), desc = 'Go to Implementation' },
    { 'gr', lua('vim.lsp.buf.references()'), desc = 'References' },

    { '<space>', group = 'lsp' },
    { '<space>w', group = 'lsp' },
    { '<space>wa', lua('vim.lsp.buf.add_workspace_folder()'), desc = 'Add Workspace Folder' },
    { '<space>wr', lua('vim.lsp.buf.remove_workspace_folder()'), desc = 'Remove Workspace Folder' },
    { '<space>wl', lua('print(vim.inspect(vim.lsp.buf.list_workspace_folders()))'), desc = 'Inspect Workspace Folder' },
    { '<space>e', lua('vim.diagnostic.open_float({ scope = "line", border = "single" })'), desc = 'Diagnostics' },
    { '<space>K', lua('vim.lsp.buf.hover()'), desc = 'Hover Information' },
    { '<space>f', lua('vim.lsp.buf.format({ async = true })'), desc = 'Code Formating' },
    { '<space>q', lua('vim.diagnostic.setloclist()'), desc = 'Set Loclist' },
    { '<space>D', lua('vim.lsp.buf.type_definition()'), desc = 'Type Definition' },
    { '<space>ca', lua('vim.lsp.buf.code_action()'), desc = 'Code Action' },
    { '<space>ct', '<CMD>ColorizerToggle<CR>', desc = 'Colorizer Toggle' },
    { '<space>d', group = 'diagnostics' },
    { '<space>de', lua('vim.diagnostic.enable()'), desc = 'Enable Diagnostics' },
    { '<space>dd', lua('vim.diagnostic.enable(false)'), desc = 'Disable Diagnostics' },
    { '<space>rn', lua('vim.lsp.buf.rename()'), desc = 'Rename' },

    { '<C-K>', lua('vim.lsp.buf.signature_help()'), desc = 'Signature Help' },
    { '<C-S>f', ':CtrlSF<SPACE>', desc = 'CtrlSF Search' },
    { ']d', lua('vim.diagnostic.jump({ count = 1, float = { border = "single" } })'), desc = 'Next Diagnostics' },
    { '[d', lua('vim.diagnostic.jump({ count = -1, float = { border = "single" } })'), desc = 'Previous Diagnostics' },
  })
end

return M
