-- Plugin specs for lazy.nvim. See https://lazy.folke.io/spec
return {
  -- ###############################################################################
  -- ###                              STYLING                                    ###
  -- ###############################################################################

  { 'stevearc/dressing.nvim' },
  { 'nvim-tree/nvim-tree.lua', config = function() require('nvim-tree').setup() end },
  { 'norcalli/nvim-colorizer.lua', config = function() require('colorizer').setup {} end },

  {
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = false,
    priority = 1000, -- load before everything else; the colorscheme is applied at the end of init.lua
    config = function()
      require('catppuccin').setup({
        flavour = "mocha",           -- latte, frappe, macchiato, mocha
        background = {
          -- :h background
          light = "latte",
          dark = "mocha",
        },
        transparent_background = false,           -- disables setting the background color.
        no_italic = false,                        -- Force no italic
        no_bold = false,                          -- Force no bold
        no_underline = false,                     -- Force no underline
        styles = {
          -- Handles the styles of general hi groups (see `:h highlight-args`):
          comments = { "italic" },             -- Change the style of comments
          conditionals = { "italic" },
          loops = {},
          functions = {},
          keywords = {},
          strings = {},
          variables = {},
          numbers = {},
          booleans = {},
          properties = {},
          types = {},
          operators = {},
          -- miscs = {}, -- Uncomment to turn off hard-coded styles
        },
        color_overrides = {
          all = {},
          latte = {},
          frappe = {},
          macchiato = {},
          mocha = {},
        },
        custom_highlights = function(colors)
          return {
            ["@string"] = { fg = colors.blue },
            String = { fg = colors.blue },
          }
        end,
      })
    end,
  },

  -- ###############################################################################
  -- ###                              LANGUAGES                                  ###
  -- ###############################################################################

  { 'lervag/vimtex', ft = { 'tex' }, config = function() vim.g.tex_flavor = 'latex' end },

  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',   -- 'main' is required for Neovim 0.12+; 'master' is archived
    lazy = false,      -- this plugin does not support lazy-loading
    build = function() require('nvim-treesitter').update() end,   -- ':TSUpdate' was removed on 'main'
    config = function()
      local ts = require('nvim-treesitter')
      ts.setup {
        install_dir = vim.fn.stdpath('data') .. '/site',
      }
      -- install the parsers we need (requires the tree-sitter CLI: brew install tree-sitter)
      ts.install { 'markdown', 'markdown_inline', 'lua', 'vim', 'vimdoc', 'query' }

      -- enable treesitter highlighting for any buffer that has a parser
      vim.api.nvim_create_autocmd('FileType', {
        callback = function(args)
          pcall(vim.treesitter.start, args.buf)   -- no-op when no parser for this filetype
        end,
      })
    end,
  },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    config = function()
      local ok, rm = pcall(require, 'render-markdown')
      if ok then rm.setup({}) end
    end,
  },

  {
    'fatih/vim-go',
    ft = { 'go' },
    config = function()
      -- These options are disabled to favor the nvim-lspconfig setup:
      -- GoToDefinition -> lua vim.lsp.buf.definition()
      vim.g.go_def_mapping_enabled = false
      -- GoDoc -> lua vim.lsp.buf.hover()
      vim.g.go_doc_keywordprg_enabled = false
      vim.g.go_gopls_enabled = false
      vim.g.go_fmt_fail_silently = true
    end,
  },

  -- ###############################################################################
  -- ###                              ERGONOMICS                                 ###
  -- ###############################################################################

  { 'dyng/ctrlsf.vim', event = 'BufWinEnter' },
  { 'editorconfig/editorconfig-vim', event = 'BufWinEnter' },
  { 'mattn/gist-vim', cmd = 'Gist', dependencies = { 'mattn/webapi-vim' } },
  { 'numToStr/Comment.nvim', event = 'BufWinEnter', config = function() require('Comment').setup {} end },
  { 'pechorin/any-jump.vim', cmd = 'AnyJump' },
  { 'rhysd/git-messenger.vim', cmd = 'GitMessenger' },
  { 'L3MON4D3/LuaSnip', config = function() require('luasnip.loaders.from_lua').load({}) end },
  { 'neovim/nvim-lspconfig' },
  { 'mason-org/mason.nvim', config = function() require('mason').setup() end },

  {
    'mason-org/mason-lspconfig.nvim',
    dependencies = { 'mason-org/mason.nvim', 'neovim/nvim-lspconfig' },
    config = function()
      local on_attach = function(client, bufnr)
        -- FIX: Enable semanticTokensProvider only for supported servers
        if not client.server_capabilities.semanticTokensProvider then
          client.server_capabilities.semanticTokensProvider = nil
        end

        -- if client.server_capabilities.inlayHintProvider then
        if client and client.supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
          vim.lsp.inlay_hint.enable(true)
        end
        -- end
        -- require("navigator.lspclient.mapping").setup({ client = client, bufnr = bufnr }) -- setup navigator keymaps here,
        -- require("navigator.dochighlight").documentHighlight(bufnr)
        -- require("navigator.codeAction").code_action_prompt(bufnr)
        -- Use LSP as the handler for omnifunc.
        --    See `:help omnifunc` and `:help ins-completion` for more information.
        vim.api.nvim_buf_set_option(bufnr, "omnifunc", "v:lua.vim.lsp.omnifunc")
      end

      local function lsp_names(servers)
        local names = {}
        for _, server in pairs(servers) do
          names[#names + 1] = server.name
        end
        return names
      end

      local util = require("lspconfig.util")
      local servers = {
        { name = "clangd",      opts = { on_attach = on_attach } },
        { name = "dotls",       opts = { on_attach = on_attach } },
        { name = "efm",         opts = { on_attach = on_attach } },
        { name = "taplo",       opts = { on_attach = on_attach } },
        { name = "terraformls", opts = { on_attach = on_attach } },
        { name = "texlab",      opts = { on_attach = on_attach } },
        { name = "tflint",      opts = { on_attach = on_attach } },
        { name = "zls",         opts = { on_attach = on_attach } },
        {
          name = "lua_ls",
          opts = {
            on_attach = on_attach,
            on_init = function(client)
              if client.workspace_folders then
                local path = client.workspace_folders[1].name
                if vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc") then
                  return
                end
              end

              client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
                runtime = {
                  version = "LuaJIT",
                },
                workspace = {
                  checkThirdParty = false,
                  library = {
                    vim.env.VIMRUNTIME,
                  },
                },
              })
            end,
            single_file_support = true,
            settings = {
              Lua = {
                hint = {
                  enable = true,
                },
                diagnostics = { globals = { "vim" } },
              },
            },
          },
        },
        {
          name = "gopls",
          opts = {
            on_attach = on_attach,
            single_file_support = true,
            settings = {
              gopls = {
                analyses = { unusedparams = true, shadow = true },
                completeUnimported = true,
                experimentalPostfixCompletions = true,
                gofumpt = true,
                staticcheck = true,
                hints = {
                  assignVariableTypes = false,
                  compositeLiteralFields = false,
                  compositeLiteralTypes = false,
                  constantValues = false,
                  functionTypeParameters = false,
                  parameterNames = false,
                  rangeVariableTypes = false,
                },
                codelenses = {
                  gcDetails = true,
                  generate = true,
                  regenerateCgo = true,
                  runGovulncheck = true,
                  tidy = true,
                  upgradeDependency = true,
                  vendor = true,
                },
              },
            },
          },
        },
        {
          name = "pylsp",
          opts = {
            on_attach = on_attach,
            settings = {
              pylsp = {
                plugins = {
                  pycodestyle = {
                    enabled = true,
                    maxLineLength = 100,
                  },
                  rope_completion = {
                    enabled = true,
                  },
                  jedi_completion = {
                    enabled = true,
                  },
                },
              },
            },
          },
        },
        {
          name = "marksman",
          opts = {
            on_attach = on_attach,
            filetypes = { "markdown", "quarto" },
            root_dir = util.root_pattern(".git", ".marksman.toml", "_quarto.yml"),
          },
        },
        {
          name = "rust_analyzer",
          opts = {
            on_attach = on_attach,
            settings = {
              ["rust-analyzer"] = {
                assist = { importGranularity = "module", importPrefix = "by_self" },
                cargo = { loadOutDirsFromCheck = true },
                checkOnSave = { command = "clippy" },
                completion = { autoimport = { enable = true } },
                procMacro = { enable = true },
              },
            },
          },
        },
        -- {
        --   name = "yamlls",
        --   opts = {
        --     on_attach = on_attach,
        --     settings = {
        --       yaml = {
        --         format = {
        --           enable = false,
        --         },
        --         schemaStore = {
        --           enable = true,
        --           url = "",
        --         },
        --         schemas = {
        --           kubernetes = "**/templates/*.yaml",
        --         },
        --       },
        --     },
        --   },
        -- },
      }
      require("mason").setup()

      -- Global defaults applied to every server (merged with each server's opts)
      vim.lsp.config("*", {
        inlay_hints = {
          enabled = true,
        },
        codelens = {
          enabled = true,
        },
        document_highlight = {
          enabled = true,
        },
        capabilities = {
          workspace = {
            fileOperations = {
              didRename = true,
              willRename = true,
            },
          },
        },
      })

      require("mason-lspconfig").setup({
        ensure_installed = lsp_names(servers),
        automatic_enable = false,
      })
      -- After setting up mason-lspconfig you may set up servers via lspconfig
      -- vim.lsp.config("lua_ls", {})
      -- vim.lsp.enable("lua_ls")
      -- ...
      for i, server in ipairs(servers) do
        if server.opts and next(server.opts) ~= nil then
          vim.lsp.config(server.name, server.opts)
        end
        vim.lsp.enable(server.name)
      end
    end,
  },

  {
    'hedyhli/outline.nvim',
    cmd = { 'Outline', 'OutlineOpen' },
    config = function() require('outline').setup({ outline_window = { wrap = true } }) end,
  },

  {
    'folke/which-key.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    config = function()
      require('which-key').setup { plugins = { spelling = { enabled = true, suggestions = 20 } } }
      require('user.keymaps').setup()
    end,
  },

  {
    'rmagatti/goto-preview',
    event = 'BufWinEnter',
    config = function() require('goto-preview').setup { default_mappings = true } end,
  },

  {
    'folke/todo-comments.nvim',
    event = 'BufWinEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function() require('todo-comments').setup {} end,
  },

  {
    'lewis6991/gitsigns.nvim',
    event = 'BufWinEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      require('gitsigns').setup {
        current_line_blame = true,
        current_line_blame_opts = {
          virt_text = true,
          virt_text_pos = 'eol',             -- 'eol' | 'overlay' | 'right_align'
          delay = 1000,
        },
        -- current_line_blame_formatter_opts = { relative_time = false },
      }
    end,
  },

  {
    'nvim-telescope/telescope.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      require('telescope').setup {
        defaults = {
          sorting_strategy = 'ascending',
          layout_config = { prompt_position = 'top' },
          set_env = { ['COLORTERM'] = 'truecolor' },
          color_devicons = false,
          file_ignore_patterns = { 'vendor', 'node_modules' },
        },
      }
    end,
  },
}
